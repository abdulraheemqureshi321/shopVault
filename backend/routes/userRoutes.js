const router = require('express').Router();
const { auth } = require('../middlewares/auth');
const {
  getProfile, updateProfile, addAddress, getAddresses, deleteAddress,
  toggleWishlist, getWishlist,
} = require('../controllers/userController');

router.use(auth);
router.get('/profile', getProfile);
router.put('/profile', updateProfile);
router.post('/address', addAddress);
router.get('/address', getAddresses);
router.delete('/address/:id', deleteAddress);
router.post('/wishlist', toggleWishlist);
router.get('/wishlist', getWishlist);

module.exports = router;
