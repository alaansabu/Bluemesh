const express = require('express');
const FilesController = require('../controllers/filesController');
const { verifyToken } = require('../middleware/auth');
const { tryCatch } = require('../utils/errorHandler');

const router = express.Router();

/**
 * GET /api/files/:fileId
 * Download file from GridFS (public)
 */
router.get('/:fileId', tryCatch(FilesController.downloadFile));

/**
 * DELETE /api/files/:fileId
 * Delete file from GridFS (protected)
 * Headers: Authorization: Bearer <token>
 */
router.delete('/:fileId', verifyToken, tryCatch(FilesController.deleteFile));

/**
 * GET /api/files/info/:fileId
 * Get file information (protected)
 * Headers: Authorization: Bearer <token>
 */
router.get('/info/:fileId', verifyToken, tryCatch(FilesController.getFileInfo));

/**
 * GET /api/files
 * List all files with pagination (protected)
 * Query: ?section=<section>&limit=<limit>&skip=<skip>
 * Headers: Authorization: Bearer <token>
 */
router.get('/', verifyToken, tryCatch(FilesController.listFiles));

module.exports = router;
