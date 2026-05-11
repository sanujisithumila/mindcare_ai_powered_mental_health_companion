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

### `POST /sendBookingEmails`

Sends booking confirmation emails to both the user and counselor.

**Headers:**
```
Authorization: Bearer <Firebase ID Token>
Content-Type: application/json
```

**Body:**
```json
{
  "bookingId": "booking_abc123",
  "userEmail": "user@example.com",
  "userName": "Alex",
  "counselorEmail": "counselor@example.com",
  "counselorName": "Aruni Jayawardana",
  "sessionDate": "2026-03-27",
  "sessionTime": "08:00 PM",
  "feeLkr": 4500
}
```

### SMTP Configuration (required for email sending)

Add these to `backend/.env`:

```env
SMTP_HOST=smtp.yourprovider.com
SMTP_PORT=587
SMTP_USER=your_user
SMTP_PASS=your_password
MAIL_FROM=MindCare <no-reply@mindcare.app>
```

If SMTP is not configured, `/sendBookingEmails` returns `202` and skips sending without failing booking flow.

## Notes

- Only `card` payment method is enabled (Visa/MasterCard).
- To restrict to Visa/MasterCard in the Stripe Dashboard: **Dashboard → Settings → Payment Methods → Cards** → uncheck Amex, etc.
- For production, deploy behind HTTPS (e.g., Railway, Render, or a VPS with Nginx + Let's Encrypt).
