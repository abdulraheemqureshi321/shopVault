const Review = require('../models/Review');
const Product = require('../models/Product');

// POST /api/reviews
exports.createReview = async (req, res, next) => {
  try {
    const { productId, rating, comment } = req.body;

    const existing = await Review.findOne({ user: req.user._id, product: productId });
    if (existing) {
      return res.status(400).json({ success: false, message: 'You already reviewed this product.' });
    }

    const review = await Review.create({
      user: req.user._id,
      product: productId,
      rating,
      comment,
      userName: req.user.name,
      userAvatar: req.user.avatar,
    });

    // Update product rating
    const reviews = await Review.find({ product: productId });
    const avgRating = reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length;
    await Product.findByIdAndUpdate(productId, {
      ratings: Math.round(avgRating * 10) / 10,
      numReviews: reviews.length,
    });

    res.status(201).json({ success: true, message: 'Review added!', data: { review } });
  } catch (error) {
    next(error);
  }
};

// GET /api/reviews/:productId
exports.getProductReviews = async (req, res, next) => {
  try {
    const reviews = await Review.find({ product: req.params.productId })
      .sort({ createdAt: -1 })
      .limit(50);

    res.json({ success: true, data: { reviews } });
  } catch (error) {
    next(error);
  }
};
