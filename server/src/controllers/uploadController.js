const mongoose = require('mongoose');
const { getGridFSBucket } = require('../config/database');
const { AppError } = require('../utils/errorHandler');

class UploadController {
  /**
   * Upload file to GridFS
   */
  static async uploadFile(req, res) {
    if (!req.file) {
      throw new AppError('No file provided', 400);
    }

    try {
      const bucket = getGridFSBucket();
      const filename = `${Date.now()}-${req.file.originalname}`;

      // Create upload stream
      const uploadStream = bucket.openUploadStream(filename, {
        metadata: {
          section: req.body.section || 'general',
          uploadedBy: req.user.email,
          originalName: req.file.originalname,
          contentType: req.file.mimetype,
          uploadedAt: new Date().toISOString()
        }
      });

      // Handle completion
      uploadStream.on('finish', (file) => {
        res.status(201).json({
          success: true,
          message: 'File uploaded successfully',
          file: {
            fileId: file._id.toString(),
            filename: file.filename,
            size: file.length,
            uploadedAt: file.uploadDate,
            url: `/api/files/${file._id}`
          }
        });
      });

      // Handle errors
      uploadStream.on('error', (error) => {
        console.error('GridFS upload error:', error);
        res.status(500).json({
          success: false,
          message: 'File upload failed',
          error: error.message
        });
      });

      // Write file buffer
      uploadStream.write(req.file.buffer);
      uploadStream.end();

    } catch (error) {
      console.error('Upload error:', error);
      throw new AppError(`Upload failed: ${error.message}`, 500);
    }
  }

  /**
   * Download file from GridFS
   */
  static async downloadFile(req, res) {
    const { fileId } = req.params;

    // Validate ObjectId
    if (!mongoose.Types.ObjectId.isValid(fileId)) {
      throw new AppError('Invalid file ID', 400);
    }

    try {
      const bucket = getGridFSBucket();
      const db = mongoose.connection.db;

      // Check if file exists
      const fileInfo = await db.collection('uploads.files').findOne({
        _id: new mongoose.Types.ObjectId(fileId)
      });

      if (!fileInfo) {
        throw new AppError('File not found', 404);
      }

      // Set response headers
      res.set('Content-Type', fileInfo.metadata?.contentType || 'application/octet-stream');
      res.set('Content-Length', fileInfo.length);
      res.set('Content-Disposition', `inline; filename="${fileInfo.filename}"`);

      // Stream file
      const downloadStream = bucket.openDownloadStream(
        new mongoose.Types.ObjectId(fileId)
      );

      downloadStream.on('error', (error) => {
        console.error('Download error:', error);
        if (!res.headersSent) {
          res.status(500).json({
            success: false,
            message: 'Download failed'
          });
        }
      });

      downloadStream.pipe(res);

    } catch (error) {
      console.error('Download error:', error);
      if (!res.headersSent) {
        res.status(500).json({
          success: false,
          message: 'Download failed',
          error: error.message
        });
      }
    }
  }

  /**
   * Get file info
   */
  static async getFileInfo(req, res) {
    const { fileId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(fileId)) {
      throw new AppError('Invalid file ID', 400);
    }

    const db = mongoose.connection.db;
    const fileInfo = await db.collection('uploads.files').findOne({
      _id: new mongoose.Types.ObjectId(fileId)
    });

    if (!fileInfo) {
      throw new AppError('File not found', 404);
    }

    res.status(200).json({
      success: true,
      file: {
        fileId: fileInfo._id.toString(),
        filename: fileInfo.filename,
        size: fileInfo.length,
        uploadedAt: fileInfo.uploadDate,
        contentType: fileInfo.metadata?.contentType,
        section: fileInfo.metadata?.section,
        uploadedBy: fileInfo.metadata?.uploadedBy
      }
    });
  }

  /**
   * Delete file from GridFS
   */
  static async deleteFile(req, res) {
    const { fileId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(fileId)) {
      throw new AppError('Invalid file ID', 400);
    }

    try {
      const bucket = getGridFSBucket();
      const db = mongoose.connection.db;

      // Check if file exists
      const fileInfo = await db.collection('uploads.files').findOne({
        _id: new mongoose.Types.ObjectId(fileId)
      });

      if (!fileInfo) {
        throw new AppError('File not found', 404);
      }

      // Delete file
      await bucket.delete(new mongoose.Types.ObjectId(fileId));

      res.status(200).json({
        success: true,
        message: 'File deleted successfully',
        fileId: fileId
      });

    } catch (error) {
      console.error('Delete error:', error);
      throw new AppError(`Deletion failed: ${error.message}`, 500);
    }
  }
}

module.exports = UploadController;
