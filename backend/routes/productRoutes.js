const router = require('express').Router();
const { getProducts, getProduct, searchProducts, getProductsByCategory } = require('../controllers/productController');

router.get('/', getProducts);
router.get('/search', searchProducts);
router.get('/category/:categoryId', getProductsByCategory);
router.get('/:id', getProduct);

module.exports = router;
