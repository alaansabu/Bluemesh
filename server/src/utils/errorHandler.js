class AppError extends Error {
  constructor(message, statusCode = 500) {
    super(message);
    this.statusCode = statusCode;
    this.timestamp = new Date().toISOString();
  }
}

const handleError = (error) => {
  if (error instanceof AppError) {
    return {
      statusCode: error.statusCode,
      success: false,
      message: error.message,
      timestamp: error.timestamp
    };
  }

  // MongoDB validation error
  if (error.name === 'ValidationError') {
    return {
      statusCode: 400,
      success: false,
      message: 'Validation Error',
      details: Object.values(error.errors).map(err => err.message)
    };
  }

  // MongoDB duplicate key error
  if (error.code === 11000) {
    const field = Object.keys(error.keyPattern)[0];
    return {
      statusCode: 400,
      success: false,
      message: `${field} already exists`
    };
  }

  // JWT errors
  if (error.name === 'JsonWebTokenError') {
    return {
      statusCode: 401,
      success: false,
      message: 'Invalid token'
    };
  }

  if (error.name === 'TokenExpiredError') {
    return {
      statusCode: 401,
      success: false,
      message: 'Token expired. Please login again.'
    };
  }

  // Default error
  return {
    statusCode: error.statusCode || 500,
    success: false,
    message: error.message || 'Internal Server Error',
    ...(process.env.NODE_ENV === 'development' && { stack: error.stack })
  };
};

const tryCatch = (fn) => {
  return async (req, res, next) => {
    try {
      await fn(req, res, next);
    } catch (error) {
      console.error('Error:', error);
      const errorResponse = handleError(error);
      res.status(errorResponse.statusCode).json(errorResponse);
    }
  };
};

module.exports = {
  AppError,
  handleError,
  tryCatch
};
