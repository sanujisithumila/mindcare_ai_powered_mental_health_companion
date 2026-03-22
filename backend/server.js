/**
 * MindCare – Stripe Payment Backend
 * Express server that creates Stripe PaymentIntents for the Flutter app.
 *
 * Run:  node server.js
 * Port: 3000 (configurable via PORT env var)
 *
 * Flutter connection:
 *  - Android emulator  → http://10.0.2.2:3000/createPaymentIntent
 *  - iOS simulator     → http://localhost:3000/createPaymentIntent
 *  - Physical device   → http://<YOUR_MACHINE_LAN_IP>:3000/createPaymentIntent
 */

const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '.env') });
const express = require('express');
const cors    = require('cors');
const Stripe  = require('stripe');
const admin   = require('firebase-admin');

// ── Firebase Admin initialisation ────────────────────────────────────────────
if (!admin.apps.length) {
  // If you have a service-account key file, set SERVICE_ACCOUNT_PATH in .env
  // Otherwise, Application Default Credentials (gcloud auth) are used.
  if (process.env.SERVICE_ACCOUNT_PATH) {
    const serviceAccount = require(process.env.SERVICE_ACCOUNT_PATH);
    admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
  } else {
    admin.initializeApp();
  }
}

// ── Stripe initialisation ─────────────────────────────────────────────────────
const stripeSecretKey = process.env.STRIPE_SECRET_KEY;
if (!stripeSecretKey) {
  console.error('❌  STRIPE_SECRET_KEY is not set in .env');
  process.exit(1);
}
const stripe = Stripe(stripeSecretKey);

// ── Express setup ─────────────────────────────────────────────────────────────
const app  = express();
const PORT = process.env.PORT || 3001;

app.use(cors());
app.use(express.json());

// ── Middleware: verify Firebase ID Token ─────────────────────────────────────
async function verifyFirebaseToken(req, res, next) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing or invalid Authorization header' });
  }
  const idToken = authHeader.split('Bearer ')[1];
  try {
    const decoded = await admin.auth().verifyIdToken(idToken);
    req.uid = decoded.uid;
    next();
  } catch (err) {
    console.error('Token verification failed:', err.message);
    return res.status(401).json({ error: 'Unauthorized – invalid Firebase ID token' });
  }
}

// ── POST /createPaymentIntent ─────────────────────────────────────────────────
app.post('/createPaymentIntent', verifyFirebaseToken, async (req, res) => {
  try {
    const { amount, currency = 'lkr', bookingId } = req.body;

    // Stripe enforces a global ~USD $0.50 minimum for all currencies.
    // We keep a conservative floor in the smallest currency unit.
    const minAmount = 50;
    if (!amount || typeof amount !== 'number' || amount < minAmount) {
      return res.status(400).json({
        error: `Amount too low. Minimum is ${minAmount} (smallest currency unit). Received: ${amount}.`,
      });
    }

    console.log(`[PaymentIntent] uid=${req.uid} bookingId=${bookingId} amount=${amount} ${currency.toUpperCase()}`);

    const paymentIntent = await stripe.paymentIntents.create({
      amount,
      currency: currency.toLowerCase(),
      // Card + Visa/MasterCard only — restrict via dashboard, or:
      payment_method_types: ['card'],
      metadata: {
        bookingId: bookingId ?? '',
        userId: req.uid,
      },
    });

    return res.status(200).json({
      clientSecret: paymentIntent.client_secret,
      paymentIntentId: paymentIntent.id,
    });
  } catch (err) {
    console.error('[PaymentIntent] Error:', err.message);
    return res.status(500).json({ error: err.message });
  }
});

// ── Health check ──────────────────────────────────────────────────────────────
app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'MindCare Payment Backend', ts: new Date() });
});

// ── Friendly hint for GET /createPaymentIntent (browser test) ────────────────
app.get('/createPaymentIntent', (req, res) => {
  res.status(405).json({
    error: 'Method Not Allowed',
    hint: 'This endpoint only accepts POST requests with a JSON body from the Flutter app.',
    example: { amount: 5000, currency: 'lkr', bookingId: 'abc123' },
  });
});

// ── Root info route ───────────────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({
    service: 'MindCare Payment Backend',
    status: 'running',
    endpoints: [
      'POST /createPaymentIntent  — create Stripe PaymentIntent (requires Firebase Bearer token)',
      'GET  /health               — server health check',
    ],
  });
});

// ── Start server ──────────────────────────────────────────────────────────────
const server = app.listen(PORT, () => {
  console.log(`✅  MindCare payment server running on port ${PORT}`);
  console.log(`    POST http://localhost:${PORT}/createPaymentIntent`);
  // Print LAN IP so you know what to put in Flutter .env for physical device
  try {
    const { networkInterfaces } = require('os');
    const nets = networkInterfaces();
    for (const name of Object.keys(nets)) {
      for (const net of nets[name]) {
        if (net.family === 'IPv4' && !net.internal) {
          console.log(`    Physical device URL: http://${net.address}:${PORT}/createPaymentIntent`);
        }
      }
    }
  } catch (_) {}
});

server.on('error', (err) => {
  if (err.code === 'EADDRINUSE') {
    console.error(`❌  Port ${PORT} is already in use.`);
    console.error(`    Run this to free it (PowerShell):`);
    console.error(`    $p = (Get-NetTCPConnection -LocalPort ${PORT}).OwningProcess; Stop-Process -Id $p -Force`);
    process.exit(1);
  } else {
    throw err;
  }
});
