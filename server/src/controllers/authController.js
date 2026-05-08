const jwt = require('jsonwebtoken');
const User = require('../models/User');
const { AppError } = require('../utils/errorHandler');

class AuthController {
  /**
   * User Login
   * @param {Object} req - Express request object
   * @param {Object} res - Express response object
   */
  static async login(req, res) {
    const { email, password } = req.body;

    // Validation
    if (!email || !password) {
      throw new AppError('Email and password are required', 400);
    }

    // Find user
    const user = await User.findOne({ email: email.toLowerCase() });
    if (!user) {
      throw new AppError('Invalid email or password', 401);
    }

    // Verify password
    const isPasswordValid = await user.comparePassword(password);
    if (!isPasswordValid) {
      throw new AppError('Invalid email or password', 401);
    }

    // Generate JWT
    const token = jwt.sign(
      { userId: user._id, email: user.email, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: '24h' }
    );

    // Update last login
    user.lastLogin = new Date();
    await user.save();

    res.status(200).json({
      success: true,
      message: 'Login successful',
      token,
      user: {
        id: user._id,
        email: user.email,
        role: user.role
      }
    });
  }

  /**
   * Verify JWT Token
   * @param {Object} req - Express request object
   * @param {Object} res - Express response object
   */
  static async verifyToken(req, res) {
    // The token is already verified by the middleware
    // req.user is populated by the middleware
    res.status(200).json({
      success: true,
      message: 'Token is valid',
      user: req.user
    });
  }

  /**
   * Create Default Admin User
   * @param {Object} req - Express request object
   * @param {Object} res - Express response object
   */
  static async createDefaultAdmin(req, res) {
    // Check if admin already exists
    const existingAdmin = await User.findOne({ email: process.env.ADMIN_EMAIL });
    if (existingAdmin) {
      return res.status(400).json({
        success: false,
        message: 'Admin user already exists'
      });
    }

    // Create default admin
    const admin = new User({
      email: process.env.ADMIN_EMAIL,
      passwordHash: process.env.ADMIN_PASSWORD,
      role: 'admin'
    });

    await admin.save();

    res.status(201).json({
      success: true,
      message: 'Default admin user created',
      email: admin.email
    });
  }
}

module.exports = AuthController;
