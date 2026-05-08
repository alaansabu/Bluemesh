const express = require('express');
const cors = require('cors');
require('dotenv').config();

// Import configuration and utilities
const { connectDatabase, disconnectDatabase } = require('./config/database');
const { handleError } = require('./utils/errorHandler');

// Initialize Express app
const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ limit: '50mb', extended: true }));

// Error handling middleware
app.use((err, req, res, next) => {
  console.error('Unhandled Error:', err);
  const errorResponse = handleError(err);
  res.status(errorResponse.statusCode).json(errorResponse);
});

// Routes
app.use('/api/auth', require('./routes/auth'));
app.use('/api/content', require('./routes/content'));
app.use('/api/upload', require('./routes/upload'));
app.use('/api/files', require('./routes/files'));

// Health Check Endpoint
app.get('/health', (req, res) => {
  res.json({
    success: true,
    status: 'Server is running',
    timestamp: new Date().toISOString()
  });
});

// 404 Handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'API endpoint not found'
  });
});

// Start Server
const PORT = process.env.PORT || 5000;

const startServer = async () => {
  try {
    // Connect to MongoDB
    await connectDatabase();

    // Start listening
    const server = app.listen(PORT, () => {
      console.log(`
        server running successfuly
      `);
    });

    // Graceful shutdown
    process.on('SIGTERM', async () => {
      console.log('\n📋 SIGTERM received, shutting down gracefully...');
      server.close(async () => {
        await disconnectDatabase();
        console.log('✅ Server closed');
        process.exit(0);
      });
    });

  } catch (error) {
    console.error('❌ Failed to start server:', error.message);
    process.exit(1);
  }
};

startServer();

module.exports = app;
