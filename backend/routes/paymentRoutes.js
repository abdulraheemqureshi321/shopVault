const router = require('express').Router();
const { auth } = require('../middlewares/auth');
const { createPaymentIntent, getStripeConfig } = require('../controllers/paymentController');

router.get('/config', getStripeConfig);
router.post('/create-intent', auth, createPaymentIntent);

module.exports = router;
