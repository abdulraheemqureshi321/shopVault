// Lazy-load stripe so the app still starts without a valid key
let stripe;
const getStripe = () => {
  if (!stripe) {
    stripe = require('stripe')(process.env.STRIPE_SECRET_KEY);
  }
  return stripe;
};

// POST /api/payment/create-intent
exports.createPaymentIntent = async (req, res, next) => {
  try {
    if (!process.env.STRIPE_SECRET_KEY || process.env.STRIPE_SECRET_KEY.startsWith('sk_test_your')) {
      return res.status(503).json({ success: false, message: 'Stripe is not configured. Please add your Stripe secret key.' });
    }

    const { amount, currency = 'pkr' } = req.body;

    const paymentIntent = await getStripe().paymentIntents.create({
      amount: Math.round(amount * 100), // Stripe expects amount in smallest currency unit
      currency,
      metadata: { userId: req.user._id.toString() },
    });

    res.json({
      success: true,
      data: {
        clientSecret: paymentIntent.client_secret,
        paymentIntentId: paymentIntent.id,
      },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/payment/config
exports.getStripeConfig = async (req, res, next) => {
  try {
    res.json({
      success: true,
      data: { publishableKey: process.env.STRIPE_PUBLISHABLE_KEY || '' },
    });
  } catch (error) {
    next(error);
  }
};
