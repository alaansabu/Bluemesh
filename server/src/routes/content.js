const express = require('express');
const router = express.Router();
const ContentController = require('../controllers/contentController');
const { verifyToken } = require('../middleware/auth');
const { tryCatch } = require('../utils/errorHandler');

/**
 * GET /api/content
 * Get all page content (public)
 */
router.get('/', tryCatch(async (req, res) => {
  const content = await ContentController.getAllContent();
  res.status(200).json({
    success: true,
    data: content
  });
}));

/**
 * GET /api/content/:section
 * Get specific page section (public)
 * Sections: hero, feature1, feature2, band, contact
 */
router.get('/:section', tryCatch(async (req, res) => {
  const { section } = req.params;
  const data = await ContentController.getSection(section);
  res.status(200).json({
    success: true,
    section,
    data
  });
}));

/**
 * POST /api/content/:section
 * Update specific section (protected - requires authentication)
 * Headers: Authorization: Bearer <token>
 * Body: section data to update
 */
router.post('/:section', verifyToken, tryCatch(async (req, res) => {
  const { section } = req.params;
  const updateData = req.body;
  const data = await ContentController.updateSection(section, updateData);
  res.status(200).json({
    success: true,
    message: `Section '${section}' updated successfully`,
    data
  });
}));

/**
 * GET /api/content/dashboard/stats
 * Get dashboard statistics (protected)
 */
router.get('/dashboard/stats', verifyToken, tryCatch(async (req, res) => {
  const stats = await ContentController.getDashboardStats();
  res.status(200).json({
    success: true,
    stats
  });
}));

module.exports = router;
