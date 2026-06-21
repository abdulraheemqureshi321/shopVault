require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const Category = require('../models/Category');
const Product = require('../models/Product');
const User = require('../models/User');

const categories = [
  { name: 'Electronics', icon: '💻', description: 'Gadgets, devices & accessories', image: 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=400' },
  { name: 'Fashion', icon: '👗', description: 'Clothing, shoes & accessories', image: 'https://images.unsplash.com/photo-1445205170230-053b83016050?w=400' },
  { name: 'Home & Living', icon: '🏠', description: 'Furniture, decor & kitchen', image: 'https://images.unsplash.com/photo-1484101403633-562f891dc89a?w=400' },
  { name: 'Beauty', icon: '💄', description: 'Skincare, makeup & grooming', image: 'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=400' },
  { name: 'Sports', icon: '⚽', description: 'Fitness, outdoor & sports gear', image: 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=400' },
  { name: 'Books', icon: '📚', description: 'Fiction, non-fiction & textbooks', image: 'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?w=400' },
];

const seedDB = async () => {
  try {
    await connectDB();
    console.log('🌱 Seeding database...');

    // Clear existing data
    await Category.deleteMany({});
    await Product.deleteMany({});

    // Create categories
    const createdCategories = await Category.insertMany(categories);
    console.log(`✅ Created ${createdCategories.length} categories`);

    const catMap = {};
    createdCategories.forEach(c => { catMap[c.name] = c._id; });

    // Create products
    const products = [
      // Electronics
      { name: 'Wireless Noise-Cancelling Headphones', description: 'Premium over-ear headphones with active noise cancellation, 40-hour battery life, and Hi-Res audio support. Features adaptive sound control and speak-to-chat technology.', price: 12999, discountPrice: 9999, images: ['https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600', 'https://images.unsplash.com/photo-1583394838336-acd977736f90?w=600'], category: catMap['Electronics'], brand: 'SoundMax', stock: 50, sizes: [], colors: [{ name: 'Midnight Black', hex: '#1a1a2e' }, { name: 'Silver', hex: '#c0c0c0' }], isFeatured: true, tags: ['headphones', 'wireless', 'bluetooth', 'noise-cancelling'] },
      { name: 'Smart Watch Pro Ultra', description: 'Advanced smartwatch with always-on AMOLED display, health monitoring, GPS, and 14-day battery life. Water resistant to 50m.', price: 24999, discountPrice: 19999, images: ['https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600'], category: catMap['Electronics'], brand: 'TechWear', stock: 35, sizes: ['40mm', '44mm'], colors: [{ name: 'Space Gray', hex: '#4a4a4a' }, { name: 'Rose Gold', hex: '#b76e79' }], isFeatured: true, tags: ['smartwatch', 'fitness', 'health'] },
      { name: 'Portable Bluetooth Speaker', description: 'Waterproof portable speaker with 360° sound, deep bass, and 20-hour playtime. Perfect for outdoor adventures.', price: 5999, discountPrice: 4499, images: ['https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=600'], category: catMap['Electronics'], brand: 'BassWave', stock: 80, colors: [{ name: 'Blue', hex: '#3b82f6' }, { name: 'Red', hex: '#ef4444' }, { name: 'Black', hex: '#000000' }], isFeatured: false, tags: ['speaker', 'bluetooth', 'portable', 'waterproof'] },
      { name: 'Mechanical Gaming Keyboard', description: 'RGB mechanical keyboard with hot-swappable switches, per-key lighting, and aluminum frame. N-key rollover for gaming precision.', price: 8999, discountPrice: 7499, images: ['https://images.unsplash.com/photo-1511467687858-23d96c32e4ae?w=600'], category: catMap['Electronics'], brand: 'KeyForce', stock: 40, colors: [{ name: 'Black', hex: '#000000' }], tags: ['keyboard', 'gaming', 'mechanical', 'rgb'] },
      { name: 'Wireless Charging Pad', description: 'Fast wireless charger compatible with all Qi-enabled devices. Sleek minimalist design with LED indicator.', price: 2499, discountPrice: 1999, images: ['https://images.unsplash.com/photo-1586953208448-b95a79798f07?w=600'], category: catMap['Electronics'], brand: 'ChargeFast', stock: 100, colors: [{ name: 'White', hex: '#ffffff' }, { name: 'Black', hex: '#000000' }], tags: ['charger', 'wireless', 'qi'] },

      // Fashion
      { name: 'Premium Cotton Hoodie', description: 'Ultra-soft premium cotton blend hoodie with kangaroo pocket. Relaxed fit perfect for layering. Pre-shrunk and fade-resistant.', price: 4999, discountPrice: 3999, images: ['https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=600'], category: catMap['Fashion'], brand: 'UrbanThreads', stock: 120, sizes: ['S', 'M', 'L', 'XL', 'XXL'], colors: [{ name: 'Charcoal', hex: '#36454f' }, { name: 'Navy', hex: '#1a1a5e' }, { name: 'Olive', hex: '#556b2f' }], isFeatured: true, tags: ['hoodie', 'cotton', 'casual', 'streetwear'] },
      { name: 'Classic Leather Sneakers', description: 'Handcrafted Italian leather sneakers with memory foam insole. Versatile design that transitions from casual to smart.', price: 8999, discountPrice: 6999, images: ['https://images.unsplash.com/photo-1549298916-b41d501d3772?w=600'], category: catMap['Fashion'], brand: 'StepCraft', stock: 60, sizes: ['7', '8', '9', '10', '11', '12'], colors: [{ name: 'White', hex: '#ffffff' }, { name: 'Black', hex: '#000000' }, { name: 'Tan', hex: '#d2b48c' }], isFeatured: true, tags: ['sneakers', 'leather', 'shoes'] },
      { name: 'Slim Fit Chino Pants', description: 'Modern slim fit chinos made from stretch cotton. Comfortable all-day wear with a polished look.', price: 3499, discountPrice: 2799, images: ['https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=600'], category: catMap['Fashion'], brand: 'UrbanThreads', stock: 90, sizes: ['28', '30', '32', '34', '36'], colors: [{ name: 'Khaki', hex: '#c3b091' }, { name: 'Navy', hex: '#1a1a5e' }, { name: 'Black', hex: '#000000' }], tags: ['pants', 'chinos', 'slim-fit'] },
      { name: 'Aviator Sunglasses', description: 'Classic aviator sunglasses with polarized lenses and UV400 protection. Lightweight metal frame.', price: 2999, discountPrice: 2299, images: ['https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=600'], category: catMap['Fashion'], brand: 'ShadeCraft', stock: 70, colors: [{ name: 'Gold', hex: '#ffd700' }, { name: 'Silver', hex: '#c0c0c0' }], isFeatured: false, tags: ['sunglasses', 'aviator', 'accessories'] },
      { name: 'Minimalist Leather Watch', description: 'Elegant minimalist watch with genuine leather strap and Japanese movement. Sapphire crystal glass.', price: 6999, discountPrice: 5499, images: ['https://images.unsplash.com/photo-1524592094714-0f0654e20314?w=600'], category: catMap['Fashion'], brand: 'TimeVault', stock: 45, colors: [{ name: 'Brown', hex: '#8b4513' }, { name: 'Black', hex: '#000000' }], isFeatured: true, tags: ['watch', 'leather', 'minimalist'] },

      // Home & Living
      { name: 'Ergonomic Office Chair', description: 'Premium ergonomic chair with lumbar support, adjustable armrests, and breathable mesh back. Perfect for long work sessions.', price: 29999, discountPrice: 24999, images: ['https://images.unsplash.com/photo-1592078615290-033ee584e267?w=600'], category: catMap['Home & Living'], brand: 'ComfortPro', stock: 25, colors: [{ name: 'Black', hex: '#000000' }, { name: 'Gray', hex: '#808080' }], isFeatured: true, tags: ['chair', 'office', 'ergonomic'] },
      { name: 'Scented Candle Set', description: 'Luxury soy wax candle set with 3 signature scents: Lavender, Vanilla Bean, and Sandalwood. 60+ hours burn time each.', price: 3999, discountPrice: 2999, images: ['https://images.unsplash.com/photo-1602028915047-37269d1a73f7?w=600'], category: catMap['Home & Living'], brand: 'AromaLux', stock: 85, tags: ['candles', 'scented', 'home-decor', 'aromatherapy'] },
      { name: 'Modern Desk Lamp', description: 'LED desk lamp with 5 brightness levels, 3 color temperatures, and USB charging port. Touch control with memory function.', price: 4499, discountPrice: 3499, images: ['https://images.unsplash.com/photo-1507473885765-e6ed057ab6fe?w=600'], category: catMap['Home & Living'], brand: 'LightCraft', stock: 55, colors: [{ name: 'White', hex: '#ffffff' }, { name: 'Black', hex: '#000000' }], tags: ['lamp', 'desk', 'led', 'office'] },
      { name: 'Throw Blanket', description: 'Ultra-soft microfiber throw blanket. Perfect for cozy evenings. Machine washable and fade-resistant.', price: 2499, discountPrice: 1799, images: ['https://images.unsplash.com/photo-1580301762395-21ce6d555b43?w=600'], category: catMap['Home & Living'], brand: 'CozyNest', stock: 100, colors: [{ name: 'Cream', hex: '#fffdd0' }, { name: 'Gray', hex: '#808080' }, { name: 'Dusty Rose', hex: '#dcae96' }], tags: ['blanket', 'throw', 'cozy'] },

      // Beauty
      { name: 'Vitamin C Serum', description: 'Advanced brightening serum with 20% Vitamin C, Hyaluronic Acid, and Vitamin E. Reduces dark spots and evens skin tone.', price: 2999, discountPrice: 2499, images: ['https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=600'], category: catMap['Beauty'], brand: 'GlowLab', stock: 150, isFeatured: true, tags: ['skincare', 'serum', 'vitamin-c', 'brightening'] },
      { name: 'Natural Hair Oil Blend', description: 'Premium blend of argan, jojoba, and coconut oils for deep nourishment. Strengthens hair and adds natural shine.', price: 1999, discountPrice: 1499, images: ['https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b?w=600'], category: catMap['Beauty'], brand: 'PureRoots', stock: 200, tags: ['hair', 'oil', 'natural', 'nourishing'] },
      { name: 'Matte Lipstick Collection', description: 'Set of 6 long-lasting matte lipsticks in trending shades. Enriched with vitamin E for hydrated lips.', price: 3499, discountPrice: 2799, images: ['https://images.unsplash.com/photo-1586495777744-4413f21062fa?w=600'], category: catMap['Beauty'], brand: 'ColorPop', stock: 95, tags: ['lipstick', 'matte', 'makeup', 'cosmetics'] },

      // Sports
      { name: 'Yoga Mat Premium', description: 'Extra thick 6mm yoga mat with alignment markings. Non-slip, eco-friendly TPE material. Includes carrying strap.', price: 3999, discountPrice: 2999, images: ['https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f?w=600'], category: catMap['Sports'], brand: 'FlexFit', stock: 75, colors: [{ name: 'Purple', hex: '#8b5cf6' }, { name: 'Blue', hex: '#3b82f6' }, { name: 'Green', hex: '#10b981' }], isFeatured: false, tags: ['yoga', 'mat', 'fitness', 'exercise'] },
      { name: 'Resistance Bands Set', description: 'Set of 5 premium resistance bands with different strength levels. Includes door anchor, handles, and carrying bag.', price: 2499, discountPrice: 1999, images: ['https://images.unsplash.com/photo-1598289431512-b97b0917affc?w=600'], category: catMap['Sports'], brand: 'PowerBand', stock: 110, tags: ['resistance-bands', 'fitness', 'workout', 'home-gym'] },
      { name: 'Running Shoes Ultra', description: 'Lightweight running shoes with responsive cushioning and breathable mesh upper. Designed for road running.', price: 7999, discountPrice: 5999, images: ['https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600'], category: catMap['Sports'], brand: 'RunMax', stock: 50, sizes: ['7', '8', '9', '10', '11', '12'], colors: [{ name: 'Red', hex: '#ef4444' }, { name: 'Blue', hex: '#3b82f6' }, { name: 'Black', hex: '#000000' }], isFeatured: true, tags: ['shoes', 'running', 'sports', 'athletic'] },

      // Books
      { name: 'The Art of Clean Code', description: 'A practical guide to writing clean, maintainable, and efficient code. Covers design patterns, refactoring, and best practices.', price: 1999, discountPrice: 1499, images: ['https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=600'], category: catMap['Books'], brand: 'TechPress', stock: 200, tags: ['programming', 'coding', 'software', 'education'] },
      { name: 'Mindset: The New Psychology', description: 'Groundbreaking book on the power of mindset. Learn how a growth mindset can transform your personal and professional life.', price: 1499, discountPrice: 999, images: ['https://images.unsplash.com/photo-1512820790803-83ca734da794?w=600'], category: catMap['Books'], brand: 'MindPress', stock: 180, isFeatured: false, tags: ['self-help', 'psychology', 'mindset'] },
      { name: 'Cooking Masterclass', description: 'Over 200 recipes from world-renowned chefs. Includes step-by-step photography and expert techniques for home cooking.', price: 2999, discountPrice: 2299, images: ['https://images.unsplash.com/photo-1589998059171-988d887df646?w=600'], category: catMap['Books'], brand: 'FoodLit', stock: 120, tags: ['cooking', 'recipes', 'food', 'cookbook'] },
    ];

    const createdProducts = await Product.insertMany(products);
    console.log(`✅ Created ${createdProducts.length} products`);

    // Create admin user
    const adminExists = await User.findOne({ email: 'admin@shopvault.com' });
    if (!adminExists) {
      await User.create({
        name: 'Admin',
        email: 'admin@shopvault.com',
        password: 'admin123',
        role: 'admin',
      });
      console.log('✅ Admin user created (admin@shopvault.com / admin123)');
    }

    // Create demo user
    const demoExists = await User.findOne({ email: 'demo@shopvault.com' });
    if (!demoExists) {
      await User.create({
        name: 'Demo User',
        email: 'demo@shopvault.com',
        password: 'demo123',
        role: 'user',
        addresses: [{
          fullName: 'Demo User',
          phone: '+92 300 1234567',
          street: '123 Main Street',
          city: 'Lahore',
          state: 'Punjab',
          zipCode: '54000',
          country: 'Pakistan',
          isDefault: true,
        }],
      });
      console.log('✅ Demo user created (demo@shopvault.com / demo123)');
    }

    console.log('\n🎉 Database seeded successfully!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Seeding error:', error.message);
    process.exit(1);
  }
};

seedDB();
