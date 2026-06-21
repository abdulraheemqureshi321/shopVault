const router = require('express').Router();
const { auth } = require('../middlewares/auth');
const { createOrder, getOrders, getOrder, cancelOrder } = require('../controllers/orderController');

router.use(auth);
router.post('/', createOrder);
router.get('/', getOrders);
router.get('/:id', getOrder);
router.put('/:id/cancel', cancelOrder);

module.exports = router;
