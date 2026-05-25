// ════════════════════════════════════════════════════════
// SocialHQ Configuration
// FILL IN YOUR KEYS BELOW (see SETUP-GUIDE.md for how to get them)
// ════════════════════════════════════════════════════════

window.SOCIALHQ_CONFIG = {

  // From Supabase → Settings → API
  // Example: https://abcdefghijklm.supabase.co
  SUPABASE_URL: "PASTE_YOUR_SUPABASE_URL_HERE",

  // From Supabase → Settings → API → anon public key (safe for browsers)
  SUPABASE_ANON_KEY: "PASTE_YOUR_SUPABASE_ANON_KEY_HERE",

  // From Stripe → Payment Links (create one per plan)
  // Example: https://buy.stripe.com/abc123
  STRIPE_LINKS: {
    starter:  "PASTE_STARTER_PAYMENT_LINK_HERE",
    pro:      "PASTE_PRO_PAYMENT_LINK_HERE",
    business: "PASTE_BUSINESS_PAYMENT_LINK_HERE"
  }

};
