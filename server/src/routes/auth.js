const express = require('express');
const router = express.Router();
const AuthController = require('../controllers/authController');
const { verifyToken } = require('../middleware/auth');
const { tryCatch } = require('../utils/errorHandler');

/**
 * POST /api/auth/login
 * Login with email and password
 * Body: { email, password }
 */
router.post('/login', tryCatch(AuthController.login));

/**
 * POST /api/auth/verify
 * Verify JWT token
 * Headers: Authorization: Bearer <token>
 */
router.post('/verify', verifyToken, tryCatch(AuthController.verifyToken));

/**
 * POST /api/auth/admin
 * Create default admin user (development only)
 */
router.post('/admin', tryCatch(AuthController.createDefaultAdmin));

module.exports = router;
