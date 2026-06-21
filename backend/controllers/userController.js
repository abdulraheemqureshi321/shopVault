const User = require('../models/User');

// GET /api/users/profile
exports.getProfile = async (req, res, next) => {
  try {
    const user = await User.findById(req.user._id);
    res.json({
      success: true,
      data: {
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          avatar: user.avatar,
          role: user.role,
          addresses: user.addresses,
          createdAt: user.createdAt,
        },
      },
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/users/profile
exports.updateProfile = async (req, res, next) => {
  try {
    const { name, phone, avatar } = req.body;
    const user = await User.findById(req.user._id);

    if (name) user.name = name;
    if (phone) user.phone = phone;
    if (avatar) user.avatar = avatar;

    await user.save();

    res.json({
      success: true,
      message: 'Profile updated!',
      data: {
        user: { id: user._id, name: user.name, email: user.email, phone: user.phone, avatar: user.avatar },
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/users/address
exports.addAddress = async (req, res, next) => {
  try {
    const user = await User.findById(req.user._id);
    const { fullName, phone, street, city, state, zipCode, country, isDefault } = req.body;

    if (isDefault) {
      user.addresses.forEach(addr => { addr.isDefault = false; });
    }

    user.addresses.push({ fullName, phone, street, city, state, zipCode, country, isDefault });
    await user.save();

    res.status(201).json({ success: true, message: 'Address added!', data: { addresses: user.addresses } });
  } catch (error) {
    next(error);
  }
};

// GET /api/users/address
exports.getAddresses = async (req, res, next) => {
  try {
    const user = await User.findById(req.user._id);
    res.json({ success: true, data: { addresses: user.addresses } });
  } catch (error) {
    next(error);
  }
};

// DELETE /api/users/address/:id
exports.deleteAddress = async (req, res, next) => {
  try {
    const user = await User.findById(req.user._id);
    user.addresses = user.addresses.filter(addr => addr._id.toString() !== req.params.id);
    await user.save();
    res.json({ success: true, message: 'Address removed.', data: { addresses: user.addresses } });
  } catch (error) {
    next(error);
  }
};

// POST /api/users/wishlist
exports.toggleWishlist = async (req, res, next) => {
  try {
    const { productId } = req.body;
    const user = await User.findById(req.user._id);

    const index = user.wishlist.indexOf(productId);
    if (index > -1) {
      user.wishlist.splice(index, 1);
      await user.save();
      res.json({ success: true, message: 'Removed from wishlist.', data: { inWishlist: false } });
    } else {
      user.wishlist.push(productId);
      await user.save();
      res.json({ success: true, message: 'Added to wishlist!', data: { inWishlist: true } });
    }
  } catch (error) {
    next(error);
  }
};

// GET /api/users/wishlist
exports.getWishlist = async (req, res, next) => {
  try {
    const user = await User.findById(req.user._id).populate('wishlist');
    res.json({ success: true, data: { products: user.wishlist } });
  } catch (error) {
    next(error);
  }
};
