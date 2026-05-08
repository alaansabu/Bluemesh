const express = require('express');
const multer = require('multer');
const UploadController = require('../controllers/uploadController');
const { verifyToken } = require('../middleware/auth');
const { tryCatch } = require('../utils/errorHandler');

const router = express.Router();

// Configure Multer for memory storage
const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: parseInt(process.env.MAX_IMAGE_SIZE) || 5242880 // 5MB default
  },
  fileFilter: (req, file, cb) => {
    // Allow common image types
    const allowedMimeTypes = [
      'image/jpeg',
      'image/png',
      'image/gif',
      'image/webp',
      'image/svg+xml'
    ];
    
    if (allowedMimeTypes.includes(file.mimetype)) {
      cb(null, true);
    } else {
      cb(new Error(`File type not allowed. Allowed types: ${allowedMimeTypes.join(', ')}`));
    }
  }
});

/**
 * POST /api/upload
 * Upload file to GridFS
 * Headers: Authorization: Bearer <token>
 * Body: form-data with 'file' field and optional 'section'
 */
router.post('/', verifyToken, upload.single('file'), tryCatch(UploadController.uploadFile));

/**
 * GET /api/upload/:fileId
 * Download file from GridFS (public)
 */
router.get('/:fileId', tryCatch(UploadController.downloadFile));

module.exports = router;
