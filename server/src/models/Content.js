const mongoose = require('mongoose');

// Define nested schemas for each section
const heroSchema = new mongoose.Schema({
  title: {
    type: String,
    default: 'BlueMesh'
  },
  subtitle: {
    type: String,
    default: 'Connected When It Counts'
  },
  backgroundImageId: {
    type: mongoose.Schema.Types.ObjectId,
    default: null
  }
}, { _id: false });

const featureSchema = new mongoose.Schema({
  title: String,
  description: String,
  imageId: mongoose.Schema.Types.ObjectId
}, { _id: false });

const bandFeatureSchema = new mongoose.Schema({
  title: String,
  description: String
}, { _id: false });

const bandSchema = new mongoose.Schema({
  title: {
    type: String,
    default: 'The BlueMesh Band'
  },
  subtitle: {
    type: String,
    default: 'Engineered for adventure'
  },
  imageId: mongoose.Schema.Types.ObjectId,
  features: [bandFeatureSchema]
}, { _id: false });

const contactSchema = new mongoose.Schema({
  email: {
    type: String,
    default: 'hello@bluemesh.io'
  },
  support: {
    type: String,
    default: 'support@bluemesh.io'
  },
  social: {
    type: String,
    default: '@bluemesh'
  }
}, { _id: false });

// Main content schema
const contentSchema = new mongoose.Schema({
  section: {
    type: String,
    default: 'all'
  },
  hero: heroSchema,
  feature1: featureSchema,
  feature2: featureSchema,
  band: bandSchema,
  contact: contactSchema,
}, { timestamps: true });

module.exports = mongoose.model('Content', contentSchema);
