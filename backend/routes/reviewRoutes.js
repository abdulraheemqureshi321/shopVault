const router = require('express').Router();
const { auth } = require('../middlewares/auth');
const { createReview, getProductReviews } = require('../controllers/reviewController');

router.get('/:productId', getProductReviews);
router.post('/', auth, createReview);

module.exports = router;
