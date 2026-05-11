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
const nodemailer = require('nodemailer');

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
const db = admin.firestore();

// ── Stripe initialisation ─────────────────────────────────────────────────────
const stripeSecretKey = process.env.STRIPE_SECRET_KEY;
if (!stripeSecretKey) {
  console.error('❌  STRIPE_SECRET_KEY is not set in .env');
  process.exit(1);
}
const stripe = Stripe(stripeSecretKey);

// ── Mail transport (optional, SMTP) ────────────────────────────────────────
const smtpHost = process.env.SMTP_HOST;
const smtpPort = Number(process.env.SMTP_PORT || 587);
const smtpUser = process.env.SMTP_USER;
const smtpPass = process.env.SMTP_PASS;
const mailFrom = process.env.MAIL_FROM || smtpUser || 'no-reply@mindcare.local';

const mailer = smtpHost && smtpUser && smtpPass
  ? nodemailer.createTransport({
      host: smtpHost,
      port: smtpPort,
      secure: smtpPort === 465,
      auth: {
        user: smtpUser,
        pass: smtpPass,
      },
    })
  : null;

// ── Express setup ─────────────────────────────────────────────────────────────
const app  = express();
const PORT = process.env.PORT || 3001;
const DEFAULT_TIMEZONE = process.env.DEFAULT_TIMEZONE || 'Asia/Colombo';
const ENABLE_FCM_SCHEDULER = process.env.ENABLE_FCM_SCHEDULER !== 'false';
const FCM_SCHEDULER_INTERVAL_MS = Number(
  process.env.FCM_SCHEDULER_INTERVAL_MS || 5 * 60 * 1000,
);
const GEMINI_MODEL = process.env.GEMINI_MODEL || 'gemini-3.1-flash-lite-preview';
const GEMINI_FALLBACK_MODELS = String(
  process.env.GEMINI_FALLBACK_MODELS || 'gemini-2.5-flash,gemini-2.0-flash',
)
  .split(',')
  .map((m) => m.trim())
  .filter(Boolean);
const GEMINI_API_KEY = process.env.GEMINI_API_KEY;

let schedulerHandle = null;

app.use(cors());
app.use(express.json());

function _toLocalDate(date, timeZone) {
  return new Date(date.toLocaleString('en-US', { timeZone }));
}

function _localDateKey(date, timeZone) {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).formatToParts(date);
  const get = (type) => parts.find((p) => p.type === type)?.value || '00';
  return `${get('year')}-${get('month')}-${get('day')}`;
}

function _dailyReminderFor(localNow, userName = '') {
  const hour = localNow.getHours();
  const minute = localNow.getMinutes();
  const name = userName ? `, ${userName}` : '';

  // Send one greeting per daypart, based on the current local time bucket.
  if (hour >= 6 && hour < 12) {
    return {
      type: 'morning_greeting',
      title: `Good morning${name}!`,
      body: 'Take a calm breath and begin your day with intention.',
    };
  }
  if (hour >= 12 && hour < 15) {
    return {
      type: 'afternoon_checkin',
      title: `Good afternoon${name}!`,
      body: 'Pause for a moment and notice how you feel right now.',
    };
  }
  if (hour >= 15 && hour < 18) {
    return {
      type: 'evening_greeting',
      title: `Good evening${name}!`,
      body: 'How has your day been? Take a moment to reflect on your experiences.',
    };
  }
  if (hour >= 18 || hour < 6) {
    return {
      type: 'goodnight',
      title: `Good night${name}!`,
      body: 'Unwind gently and prepare for restful sleep. You did great today.',
    };
  }
  return null;
}

function _parseBookingDateTime(sessionDate, sessionTime) {
  let datePart = null;
  if (sessionDate?.toDate && typeof sessionDate.toDate === 'function') {
    datePart = sessionDate.toDate();
  } else if (sessionDate instanceof Date) {
    datePart = sessionDate;
  }
  if (!datePart) return null;

  const match = String(sessionTime || '').trim().match(/^(\d{1,2}):(\d{2})\s*(AM|PM)$/i);
  if (!match) {
    return new Date(datePart.getFullYear(), datePart.getMonth(), datePart.getDate(), 0, 0, 0, 0);
  }

  let hour = Number(match[1]);
  const minute = Number(match[2]);
  const ampm = match[3].toUpperCase();
  if (ampm === 'PM' && hour !== 12) hour += 12;
  if (ampm === 'AM' && hour === 12) hour = 0;

  return new Date(
    datePart.getFullYear(),
    datePart.getMonth(),
    datePart.getDate(),
    hour,
    minute,
    0,
    0,
  );
}

function _sanitizeIdSegment(value) {
  return String(value || 'unknown').replace(/[^a-zA-Z0-9_-]/g, '_');
}

function _notificationDocId(uid, type, atMs = Date.now()) {
  return `${_sanitizeIdSegment(uid)}_${_sanitizeIdSegment(type)}_${atMs}`;
}

function _userNotificationInboxRef(uid) {
  // Path must match the Flutter app's _storeInAppNotification:
  // notifications/{uid}/inbox
  return db
    .collection('notifications')
    .doc(String(uid))
    .collection('inbox');
}

function _userNotificationDocRef(uid, notificationId) {
  return _userNotificationInboxRef(uid).doc(String(notificationId));
}

async function _sendReminderAndStore({ uid, token, title, body, type, route = '/chatbot', extraData = {}, fixedNotificationId = null }) {
  await admin.messaging().send({
    token,
    notification: { title, body },
    data: {
      type,
      route,
      uid: String(uid), // included so Flutter can verify the push is for the correct user
      ...extraData,
    },
    android: {
      priority: 'high',
      notification: {
        channelId: 'mindcare_channel',
      },
    },
    apns: {
      payload: {
        aps: {
          sound: 'default',
          contentAvailable: true,
        },
      },
    },
  });

  const createdAtMs = Date.now();
  const notificationId = fixedNotificationId || _notificationDocId(uid, type, createdAtMs);

  await _userNotificationDocRef(uid, notificationId).set({
      userId: String(uid),
      title,
      body,
      type,
      route,
      isRead: false,
      createdAtMs,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      via: 'backend_scheduler',
    });
}

async function _runDailyReminderSweep(nowUtc) {
  const tokenSnap = await db.collection('fcm_tokens').get();
  for (const tokenDoc of tokenSnap.docs) {
    const uid = tokenDoc.id;
    const token = tokenDoc.data()?.token;
    if (!token) continue;

    try {
      const userSnap = await db.collection('users').doc(uid).get();
      const userData = userSnap.exists ? userSnap.data() : {};
      const tz = userData?.timezone || DEFAULT_TIMEZONE;
      const localNow = _toLocalDate(nowUtc, tz);
      const userName = userData?.fullName || userData?.name || '';
      const reminder = _dailyReminderFor(localNow, userName);
      if (!reminder) continue;

      const key = `${reminder.type}_${_localDateKey(localNow, tz)}`;
      const notificationRef = _userNotificationDocRef(uid, key);
      const already = await notificationRef.get();
      if (already.exists) continue;

      await _sendReminderAndStore({
        uid,
        token,
        title: reminder.title,
        body: reminder.body,
        type: reminder.type,
        fixedNotificationId: key,
      });
    } catch (err) {
      console.error(`[FCM Scheduler] Daily reminder failed for uid=${uid}:`, err.message);
    }
  }
}

async function _runBookingReminderSweep(nowUtc) {
  const snap = await db
      .collection('bookings')
      .where('status', '==', 'confirmed')
      .where('reminderSentAt', '==', null)
      .get();

  for (const doc of snap.docs) {
    const booking = doc.data();
    const sessionAt = _parseBookingDateTime(booking.sessionDate, booking.sessionTime);
    if (!sessionAt) continue;

    const diffMs = sessionAt.getTime() - nowUtc.getTime();
    const diffMinutes = diffMs / (60 * 1000);
    if (diffMinutes < 0 || diffMinutes > 15) continue;

    const uid = booking.userId;
    if (!uid) continue;
    const tokenDoc = await db.collection('fcm_tokens').doc(String(uid)).get();
    const token = tokenDoc.data()?.token;
    if (!token) continue;

    const counselor = String(booking.counselorName || booking.counsellorName || 'your counselor');
    const title = 'Session reminder';
    const body = `Your session with ${counselor} starts at ${booking.sessionTime || 'the scheduled time'}.`;

    try {
      await _sendReminderAndStore({
        uid: String(uid),
        token,
        title,
        body,
        type: 'booking_reminder',
        route: '/booking_sessions',
        extraData: {
          bookingId: String(doc.id),
        },
      });

      await doc.ref.set(
        {
          reminderSentAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );
    } catch (err) {
      console.error(`[FCM Scheduler] Booking reminder failed bookingId=${doc.id}:`, err.message);
    }
  }
}

async function runFcmSchedulerSweep() {
  const nowUtc = new Date();
  await _runDailyReminderSweep(nowUtc);
  await _runBookingReminderSweep(nowUtc);
}

function startFcmScheduler() {
  if (!ENABLE_FCM_SCHEDULER) {
    console.log('ℹ️  Backend FCM scheduler disabled via ENABLE_FCM_SCHEDULER=false');
    return;
  }
  if (schedulerHandle) return;

  runFcmSchedulerSweep().catch((err) => {
    console.error('[FCM Scheduler] initial sweep failed:', err.message);
  });

  schedulerHandle = setInterval(() => {
    runFcmSchedulerSweep().catch((err) => {
      console.error('[FCM Scheduler] periodic sweep failed:', err.message);
    });
  }, FCM_SCHEDULER_INTERVAL_MS);

  console.log(`✅  Backend FCM scheduler started (interval ${FCM_SCHEDULER_INTERVAL_MS}ms)`);
}

// ── Middleware: verify Firebase ID Token ─────────────────────────────────────
async function verifyFirebaseToken(req, res, next) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    console.warn(`[Auth] Missing/invalid Authorization header on ${req.method} ${req.path}`);
    return res.status(401).json({ error: 'Missing or invalid Authorization header' });
  }
  const idToken = authHeader.split('Bearer ')[1];
  try {
    const decoded = await admin.auth().verifyIdToken(idToken);
    req.uid = decoded.uid;
    next();
  } catch (err) {
    console.error(`[Auth] Token verification failed on ${req.method} ${req.path}:`, err.message);
    return res.status(401).json({ error: 'Unauthorized – invalid Firebase ID token' });
  }
}

function _asDate(raw) {
  if (!raw) return null;
  if (raw instanceof Date) return raw;
  if (raw.toDate && typeof raw.toDate === 'function') return raw.toDate();
  if (typeof raw === 'number') return new Date(raw);
  return null;
}

function _iso(raw) {
  const date = _asDate(raw);
  return date ? date.toISOString() : null;
}

async function _safeGet(promiseFactory, fallback) {
  try {
    return await promiseFactory();
  } catch (_) {
    return fallback;
  }
}

async function _loadBackendPersonalizationContext(uid) {
  const userDoc = await _safeGet(
    () => db.collection('users').doc(uid).get(),
    null,
  );
  const userData = userDoc?.exists ? userDoc.data() : {};

  const profileDoc = await _safeGet(
    () =>
      db
        .collection('users')
        .doc(uid)
        .collection('personalization')
        .doc('JP5EPDTM')
        .collection('profile_summaries')
        .doc('latest')
        .get(),
    null,
  );

  const moodsSnap = await _safeGet(
    () =>
      db
        .collection('moods')
        .doc(uid)
        .collection('dates')
        .orderBy('timestamp', 'desc')
        .limit(14)
        .get(),
    null,
  );

  const userEventsSnap = await _safeGet(
    () =>
      db
        .collection('users')
        .doc(uid)
        .collection('user_events')
        .orderBy('eventDate', 'desc')
        .limit(10)
        .get(),
    null,
  );

  const globalEventsSnap = await _safeGet(
    () =>
      db
        .collection('user_events')
        .where('userId', '==', uid)
        .orderBy('eventDate', 'desc')
        .limit(10)
        .get(),
    null,
  );

  const journalsSnap = await _safeGet(
    () =>
      db
        .collection('users')
        .doc(uid)
        .collection('journal_entries')
        .orderBy('createdAt', 'desc')
        .limit(5)
        .get(),
    null,
  );

  const prefLatestDoc = await _safeGet(
    () =>
      db.collection('users').doc(uid).collection('preferences').doc('latest').get(),
    null,
  );
  const prefRootDoc = await _safeGet(
    () => db.collection('preferences').doc(uid).get(),
    null,
  );

  const factsSnap = await _safeGet(
    () =>
      db
        .collection('user_facts')
        .where('userId', '==', uid)
        .orderBy('extractedAt', 'desc')
        .limit(10)
        .get(),
    null,
  );

  const userFavSnap = await _safeGet(
    () =>
      db
        .collection('users')
        .doc(uid)
        .collection('favorite_videos')
        .limit(10)
        .get(),
    null,
  );

  const resourceFavSnap = await _safeGet(
    () =>
      db
        .collection('resources')
        .doc('video_favourites')
        .collection('videos')
        .where('userId', '==', uid)
        .limit(10)
        .get(),
    null,
  );

  const dedupeEvents = new Map();
  for (const snap of [userEventsSnap, globalEventsSnap]) {
    if (!snap) continue;
    for (const doc of snap.docs) {
      const data = doc.data() || {};
      const title = String(data.eventTitle || data.title || '').trim();
      const type = String(data.eventType || data.type || '').trim();
      const eventDate = _iso(data.eventDate);
      const key = `${title}|${type}|${eventDate || ''}`;
      if (!title && !type) continue;
      if (!dedupeEvents.has(key)) {
        dedupeEvents.set(key, { eventTitle: title, eventType: type, eventDate });
      }
    }
  }

  const favoriteVideoIds = new Set();
  for (const snap of [userFavSnap, resourceFavSnap]) {
    if (!snap) continue;
    for (const doc of snap.docs) {
      const data = doc.data() || {};
      const id = String(data.videoId || doc.id || '').trim();
      if (id) favoriteVideoIds.add(id);
    }
  }

  return {
    userProfileSummary: userData?.profileSummary || null,
    userLatestJournalSummary: userData?.latestJournalSummary || userData?.journalSummary || null,
    profileSummaryLatest: profileDoc?.exists ? profileDoc.data() : null,
    moods: moodsSnap
      ? moodsSnap.docs.map((d) => {
          const m = d.data() || {};
          return {
            rating: Number(m.rating || 0),
            timestamp: _iso(m.timestamp),
          };
        })
      : [],
    upcomingEvents: Array.from(dedupeEvents.values()).slice(0, 10),
    journals: journalsSnap
      ? journalsSnap.docs.map((d) => {
          const j = d.data() || {};
          return {
            title: j.title || '',
            summary: j.summary || '',
            createdAt: _iso(j.createdAt),
          };
        })
      : [],
    preferences: {
      latest: prefLatestDoc?.exists ? prefLatestDoc.data() : null,
      root: prefRootDoc?.exists ? prefRootDoc.data() : null,
    },
    facts: factsSnap
      ? factsSnap.docs.map((d) => {
          const f = d.data() || {};
          return {
            factCategory: f.factCategory || '',
            factContent: f.factContent || '',
            extractedAt: _iso(f.extractedAt),
          };
        })
      : [],
    favoriteVideos: Array.from(favoriteVideoIds).slice(0, 10),
  };
}

async function _generateGeminiReply(prompt) {
  if (!GEMINI_API_KEY) {
    throw new Error('GEMINI_API_KEY is not set in backend .env');
  }

  const _sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
  const normalizeModelName = (model) => String(model || '').replace(/^models\//i, '');
  const modelsToTry = Array.from(
    new Set([GEMINI_MODEL, ...GEMINI_FALLBACK_MODELS].map(normalizeModelName).filter(Boolean)),
  );
  let lastError = null;

  for (const model of modelsToTry) {
    for (let attempt = 1; attempt <= 2; attempt++) {
      const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${encodeURIComponent(GEMINI_API_KEY)}`;
      const resp = await fetch(url, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          contents: [{ role: 'user', parts: [{ text: prompt }] }],
          generationConfig: {
            temperature: 0.6,
            topP: 0.9,
            maxOutputTokens: 420,
          },
        }),
      });

      if (!resp.ok) {
        const body = await resp.text();
        const err = new Error(`Gemini API error ${resp.status}: ${body}`);
        err.status = resp.status;
        err.model = model;
        lastError = err;

        // Retry once for transient overload/rate-limit, otherwise move on.
        if ((resp.status === 503 || resp.status === 429) && attempt < 2) {
          await _sleep(300 * attempt);
          continue;
        }
        break;
      }

      const data = await resp.json();
      const reply = data?.candidates?.[0]?.content?.parts
        ?.map((p) => p?.text || '')
        .join('')
        .trim();

      if (!reply) {
        lastError = new Error('Gemini returned empty response');
        lastError.model = model;
        break;
      }

      return { reply, model };
    }
  }

  throw lastError || new Error('Gemini request failed');
}

// ── POST /chat (Gemini via backend, secure API key) ─────────────────────────
app.post('/chat', verifyFirebaseToken, async (req, res) => {
  try {
    const uid = req.uid;
    const t0 = Date.now();
    console.log(`[Chat] Request received uid=${uid}`);
    const {
      prompt,
      currentUserMessage,
      profileSummary,
      assembledContext,
      recentMessages,
      sessionId,
    } = req.body || {};

    if (!currentUserMessage || typeof currentUserMessage !== 'string') {
      return res.status(400).json({ error: 'currentUserMessage is required' });
    }

    if (!prompt || typeof prompt !== 'string') {
      return res.status(400).json({ error: 'prompt is required' });
    }

    const context = assembledContext || profileSummary?.assembledContext || {};
    const mood = String(context.currentMood || profileSummary?.currentMood || 'unknown');
    const tone = String(context.tonePreference || profileSummary?.tonePreference || profileSummary?.toneMode || 'unknown');
    const prefs = Array.isArray(context.preferences)
      ? context.preferences.slice(0, 3).join(', ')
      : 'none';
    const facts = Array.isArray(context.facts)
      ? context.facts.slice(0, 3).join(' | ')
      : 'none';
    console.log(
      `[Chat] Context snapshot session=${sessionId || 'none'} mood=${mood} tone=${tone} prefs=${prefs || 'none'} facts=${facts || 'none'} promptChars=${prompt.length} recentMsgs=${Array.isArray(recentMessages) ? recentMessages.length : 0}`,
    );

    const gen = await _generateGeminiReply(
      `${prompt}\n\n` +
      `BACKEND_META: ${JSON.stringify({
        uid,
        sessionId: sessionId || null,
        currentUserMessage,
      })}`,
    );

    const elapsed = Date.now() - t0;
    console.log(
      `[Chat] Reply ready model=${gen.model} chars=${gen.reply.length} elapsedMs=${elapsed}`,
    );

    return res.status(200).json({
      reply: gen.reply,
      model: gen.model,
      provider: 'gemini',
      source: 'node_backend',
      elapsedMs: elapsed,
    });
  } catch (err) {
    const message = err?.message || 'Chat backend error';
    console.error('[Chat] Error:', message);

    if (/Gemini API error 429/i.test(message)) {
      return res.status(429).json({
        error: message,
        code: 'QUOTA_EXCEEDED',
      });
    }

    if (/Gemini API error 503/i.test(message)) {
      return res.status(503).json({
        error: message,
        code: 'MODEL_OVERLOADED',
      });
    }

    if (/Gemini API error 401|Gemini API error 403/i.test(message)) {
      return res.status(502).json({
        error: message,
        code: 'UPSTREAM_AUTH_ERROR',
      });
    }

    if (/Gemini API error 404/i.test(message)) {
      return res.status(502).json({
        error: message,
        code: 'MODEL_NOT_AVAILABLE',
      });
    }

    return res.status(500).json({ error: message });
  }
});

// ── POST /createPaymentIntent ─────────────────────────────────────────────────
app.post('/createPaymentIntent', verifyFirebaseToken, async (req, res) => {
  try {
    const { amount, currency = 'lkr', bookingId } = req.body;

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

// ── Root info route ───────────────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({
    service: 'MindCare Payment Backend',
    status: 'running',
    endpoints: [
      'POST /chat                 — generate chatbot response via Gemini (requires Firebase Bearer token)',
      'POST /createPaymentIntent  — create Stripe PaymentIntent (requires Firebase Bearer token)',
      'GET  /health               — server health check',
    ],
  });
});

// ── Start server ──────────────────────────────────────────────────────────────
const server = app.listen(PORT, () => {
  console.log(`
╔════════════════════════════════════════════════════════════════╗
║  🧠 MindCare Backend Running                                  ║
║  Port: ${PORT}                                                    ║
║  Primary Model: ${GEMINI_MODEL}                    ║
║  Fallback Models: ${GEMINI_FALLBACK_MODELS.join(', ')}                          ║
║  Endpoints: /chat, /createPaymentIntent, /health             ║
╚════════════════════════════════════════════════════════════════╝
  `);
  console.log(`Set BACKEND_URL in Flutter .env to your LAN IP (manual IP config, not adb reverse).`);
  try {
    const { networkInterfaces } = require('os');
    const nets = networkInterfaces();
    for (const name of Object.keys(nets)) {
      for (const net of nets[name]) {
        if (net.family === 'IPv4' && !net.internal) {
          console.log(`    Detected LAN IP: http://${net.address}:${PORT}`);
        }
      }
    }
  } catch (_) {}

  startFcmScheduler();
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
