const mongoose = require('mongoose');
const { getGridFSBucket } = require('../config/database');
const { AppError } = require('../utils/errorHandler');

class FilesController {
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
          throw new AppError('File download failed', 500);
        }
      });

      downloadStream.pipe(res);

    } catch (error) {
      console.error('Download error:', error);
      if (!res.headersSent) {
        throw error;
      }
    }
  }

  /**
   * Delete file from GridFS
   */
  static async deleteFile(req, res) {
    const { fileId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(fileId)) {
      throw new AppError('Invalid file ID', 400);
    }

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
  }

  /**
   * Get file information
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
   * List all files (with optional filtering)
   */
  static async listFiles(req, res) {
    const { section, limit = 50, skip = 0 } = req.query;

    const db = mongoose.connection.db;
    let query = {};

    if (section) {
      query['metadata.section'] = section;
    }

    const files = await db.collection('uploads.files')
      .find(query)
      .sort({ uploadDate: -1 })
      .limit(parseInt(limit))
      .skip(parseInt(skip))
      .toArray();

    const total = await db.collection('uploads.files').countDocuments(query);

    const formattedFiles = files.map(file => ({
      fileId: file._id.toString(),
      filename: file.filename,
      size: file.length,
      uploadedAt: file.uploadDate,
      contentType: file.metadata?.contentType,
      section: file.metadata?.section,
      uploadedBy: file.metadata?.uploadedBy
    }));

    res.status(200).json({
      success: true,
      files: formattedFiles,
      pagination: {
        total,
        limit: parseInt(limit),
        skip: parseInt(skip),
        hasMore: total > (parseInt(skip) + parseInt(limit))
      }
    });
  }
}

module.exports = FilesController;
