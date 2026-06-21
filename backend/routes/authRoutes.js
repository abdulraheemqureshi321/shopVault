const router = require('express').Router();
const { register, login, forgotPassword } = require('../controllers/authController');
const { registerValidation, loginValidation } = require('../middlewares/validate');

router.post('/register', registerValidation, register);
router.post('/login', loginValidation, login);
router.post('/forgot-password', forgotPassword);

module.exports = router;
