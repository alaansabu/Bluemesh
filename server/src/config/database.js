const mongoose = require('mongoose');

let gridFSBucket = null;

const connectDatabase = async () => {
  try {
    console.log('🔗 Connecting to MongoDB...');
    console.log('📍 URI:', process.env.MONGODB_URI.replace(/:[^:]*@/, ':****@'));
    
    await mongoose.connect(process.env.MONGODB_URI);
    
    console.log('✅ MongoDB Connected Successfully');
    
    // Initialize GridFS Bucket
    const db = mongoose.connection.db;
    gridFSBucket = new mongoose.mongo.GridFSBucket(db, {
      bucketName: process.env.GRIDFS_BUCKET_NAME || 'uploads'
    });
    
    console.log('✅ GridFS Bucket Initialized');
    
    return gridFSBucket;
  } catch (error) {
    console.error('❌ Database Connection Error:', error.message);
    process.exit(1);
  }
};

const getGridFSBucket = () => {
  if (!gridFSBucket) {
    const db = mongoose.connection.db;
    gridFSBucket = new mongoose.mongo.GridFSBucket(db, {
      bucketName: process.env.GRIDFS_BUCKET_NAME || 'uploads'
    });
  }
  return gridFSBucket;
};

const disconnectDatabase = async () => {
  try {
    await mongoose.disconnect();
    console.log('✅ Database Disconnected');
  } catch (error) {
    console.error('❌ Disconnect Error:', error.message);
  }
};

module.exports = {
  connectDatabase,
  getGridFSBucket,
  disconnectDatabase,
  mongoose
};