const jwt = require('jsonwebtoken');
const { AppError } = require('../utils/errorHandler');

/**
 * JWT Verification Middleware
 * Verifies JWT token and attaches user to req.user
 */
const verifyToken = (req, res, next) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];

    if (!token) {
      throw new AppError('No token provided. Authorization required.', 401);
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();

  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({
        success: false,
        message: 'Token expired. Please login again.',
        error: 'TOKEN_EXPIRED'
      });
    }

    res.status(401).json({
      success: false,
      message: 'Invalid token',
      error: error.message
    });
  }
};

// Legacy alias for backward compatibility
const authMiddleware = verifyToken;

module.exports = { verifyToken, authMiddleware };
