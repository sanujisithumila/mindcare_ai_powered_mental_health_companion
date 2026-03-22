# MindCare – Payment Backend

Node.js / Express server that creates Stripe PaymentIntents for the Flutter app.  
Firebase ID Token verification is applied on every request so only authenticated MindCare users can create payment intents.

## Quick Start

```bash
cd backend
npm install
cp .env.example .env
# Edit .env — add your STRIPE_SECRET_KEY and SERVICE_ACCOUNT_PATH
node server.js
```

## Connecting from Flutter

| Platform | URL |
|---|---|
| Android emulator | `http://10.0.2.2:3000/createPaymentIntent` |
| iOS simulator | `http://localhost:3000/createPaymentIntent` |
| Physical device | `http://<LAN_IP>:3000/createPaymentIntent` |
| Production | `https://your-domain.com/createPaymentIntent` |

Set `BACKEND_URL` in your Flutter `.env` file.

## Endpoint

### `POST /createPaymentIntent`

**Headers:**
```
Authorization: Bearer <Firebase ID Token>
Content-Type: application/json
```

**Body:**
```json
{
  "amount": 500000,
  "currency": "lkr",
  "bookingId": "booking_abc123"
}
```
> `amount` is in the smallest currency unit (LKR has no subunit; use amount × 100 per Stripe convention).

**Response:**
```json
{
  "clientSecret": "pi_xxx_secret_yyy",
  "paymentIntentId": "pi_xxx"
}
```

## Notes

- Only `card` payment method is enabled (Visa/MasterCard).
- To restrict to Visa/MasterCard in the Stripe Dashboard: **Dashboard → Settings → Payment Methods → Cards** → uncheck Amex, etc.
- For production, deploy behind HTTPS (e.g., Railway, Render, or a VPS with Nginx + Let's Encrypt).
