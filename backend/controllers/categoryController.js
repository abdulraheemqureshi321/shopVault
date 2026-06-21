const Category = require('../models/Category');
const Product = require('../models/Product');

// GET /api/categories
exports.getCategories = async (req, res, next) => {
  try {
    const categories = await Category.find({ isActive: true }).sort({ name: 1 });

    // Get product counts
    const categoriesWithCount = await Promise.all(
      categories.map(async (cat) => {
        const count = await Product.countDocuments({ category: cat._id, isActive: true });
        return { ...cat.toObject(), productCount: count };
      })
    );

    res.json({ success: true, data: { categories: categoriesWithCount } });
  } catch (error) {
    next(error);
  }
};

// GET /api/categories/:id
exports.getCategory = async (req, res, next) => {
  try {
    const category = await Category.findById(req.params.id);
    if (!category) {
      return res.status(404).json({ success: false, message: 'Category not found.' });
    }
    res.json({ success: true, data: { category } });
  } catch (error) {
    next(error);
  }
};
