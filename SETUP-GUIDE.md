# SocialHQ Production Setup — 30 Minute Guide

You need 3 accounts (all free to start). Do them in order.

---

## 1) SUPABASE (database + auth) — 10 min

1. Go to **https://supabase.com** → Sign up (use GitHub for fastest signup)
2. Click **New Project**
   - Name: `socialhq`
   - Database password: pick a strong one, save it
   - Region: pick closest to your customers
3. Wait ~2 min for setup to finish
4. In the left sidebar, click **SQL Editor** → **New query**
5. Open `supabase-schema.sql`, copy all the contents, paste into the editor, click **Run**
6. You should see "Success. No rows returned." — that means your database is ready
7. Now get your keys: Sidebar → **Settings** (gear icon) → **API**
   - Copy **Project URL** → paste into `config.js` as `SUPABASE_URL`
   - Copy **anon public** key → paste into `config.js` as `SUPABASE_ANON_KEY`
8. (Optional) Disable email confirmation for faster testing: **Authentication → Providers → Email → uncheck "Confirm email"**

---

## 2) STRIPE (payments) — 10 min

1. Go to **https://stripe.com** → Sign up
2. You can skip business verification for now — Stripe lets you use **Test Mode** without it
3. **Top right of dashboard: toggle "Test mode" ON** (orange indicator). All test payments use card `4242 4242 4242 4242` with any future date and any CVC
4. Sidebar → **Product catalog** → **+ Add product**
   - Create three products:
     - **Starter** — $49 / month recurring
     - **Pro** — $149 / month recurring
     - **Business** — $349 / month recurring
5. For each product, after creating it, click into the product, scroll to "Pricing", click the **"..." menu next to the price → Create payment link**
6. Copy each Payment Link URL (looks like `https://buy.stripe.com/test_...`) → paste into `config.js` under `STRIPE_LINKS`

---

## 3) VERCEL (hosting) — 10 min

1. Push these 5 files to a GitHub repo:
   - `index.html`
   - `demo.html`
   - `app.html`
   - `website.html`
   - `config.js` (with your keys filled in)
2. Go to **https://vercel.com/new** → import the repo
3. Framework Preset: **Other** → Build Command **blank** → Output Directory `.`
4. Click **Deploy**

Done — your site is live!

---

## What you can test once it's live

- ✅ Sign up creates a real account (check Supabase → Authentication → Users)
- ✅ Log in works for real
- ✅ Create a campaign → refresh the page → it's still there
- ✅ Click "Upgrade to Pro" → real Stripe checkout opens
- ✅ Pay with test card `4242 4242 4242 4242` → returns to your site as a paying customer

## What's NOT yet wired up (needs additional work later)

- 🚧 Actual posting to Instagram/Facebook/TikTok — requires their developer API approvals (2-8 weeks each)
- 🚧 Trial expiration email sending — needs Resend/SendGrid setup
- 🚧 Webhooks for Stripe subscription updates — needs a serverless function (can add later)
