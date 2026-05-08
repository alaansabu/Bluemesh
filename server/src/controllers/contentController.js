const Content = require('../models/Content');
const { AppError } = require('../utils/errorHandler');

const VALID_SECTIONS = ['hero', 'feature1', 'feature2', 'band', 'contact'];

const DEFAULT_CONTENT = {
  hero: {
    title: 'BlueMesh',
    subtitle: 'Connected When It Counts',
    backgroundImageId: null
  },
  feature1: {
    title: 'Connected When It Counts',
    description: 'BlueMesh keeps your group linked through mesh networking',
    imageId: null
  },
  feature2: {
    title: 'Never Lose Your Pack',
    description: 'Real-time location sharing with your group',
    imageId: null
  },
  band: {
    title: 'The BlueMesh Band',
    subtitle: 'Engineered for adventure. Built for safety.',
    imageId: null,
    features: []
  },
  contact: {
    email: 'hello@bluemesh.io',
    support: 'support@bluemesh.io',
    social: '@bluemesh'
  }
};

class ContentController {
  /**
   * Get all content - returns content data
   */
  static async getAllContent() {
    let content = await Content.findOne();

    // Return default structure if no content exists
    if (!content) {
      return DEFAULT_CONTENT;
    }

    return content;
  }

  /**
   * Get specific section - returns section data
   */
  static async getSection(section) {
    // Validate section
    if (!VALID_SECTIONS.includes(section)) {
      throw new AppError(
        `Invalid section. Valid sections: ${VALID_SECTIONS.join(', ')}`,
        400
      );
    }

    const content = await Content.findOne();

    if (!content || !content[section]) {
      // Return default if available
      if (DEFAULT_CONTENT[section]) {
        return DEFAULT_CONTENT[section];
      }
      throw new AppError(`Section '${section}' not found`, 404);
    }

    return content[section];
  }

  /**
   * Update section - returns updated section data
   */
  static async updateSection(section, updateData) {
    // Validate section
    if (!VALID_SECTIONS.includes(section)) {
      throw new AppError(
        `Invalid section. Valid sections: ${VALID_SECTIONS.join(', ')}`,
        400
      );
    }

    if (!updateData || Object.keys(updateData).length === 0) {
      throw new AppError('No update data provided', 400);
    }

    // Get or create content document
    let content = await Content.findOne();
    
    if (!content) {
      content = new Content({
        [section]: updateData
      });
    } else {
      // Merge updates with existing data
      content[section] = {
        ...content[section],
        ...updateData
      };
    }

    await content.save();

    return content[section];
  }

  /**
   * Get dashboard stats - returns stats data
   */
  static async getDashboardStats() {
    const content = await Content.findOne();
    
    return {
      totalUpdates: content ? 1 : 0,
      lastUpdate: content ? content.updatedAt : null,
      sections: VALID_SECTIONS,
      contentExists: !!content,
      timestamp: new Date().toISOString()
    };
  }
}

module.exports = ContentController;
