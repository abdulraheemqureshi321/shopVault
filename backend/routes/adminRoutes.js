const router = require('express').Router();
const { adminAuth } = require('../middlewares/auth');
const {
  getDashboard, createProduct, updateProduct, deleteProduct,
  createCategory, updateCategory, deleteCategory,
  getAllOrders, updateOrderStatus, getAllUsers,
} = require('../controllers/adminController');

router.use(adminAuth);

// Dashboard
router.get('/dashboard', getDashboard);

// Products
router.post('/products', createProduct);
router.put('/products/:id', updateProduct);
router.delete('/products/:id', deleteProduct);

// Categories
router.post('/categories', createCategory);
router.put('/categories/:id', updateCategory);
router.delete('/categories/:id', deleteCategory);

// Orders
router.get('/orders', getAllOrders);
router.put('/orders/:id/status', updateOrderStatus);

// Users
router.get('/users', getAllUsers);

module.exports = router;
