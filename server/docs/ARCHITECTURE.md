# BlueMesh CMS Backend - Architecture Documentation

## Overview

The BlueMesh CMS backend has been refactored to use a **Model-View-Controller (MVC)** pattern for better code organization, maintainability, and scalability.

## Architecture Pattern

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client (Flutter)                         │
└─────────────────────┬───────────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Express.js Server                           │
│                    (src/server.js)                               │
├─────────────────────────────────────────────────────────────────┤
│                         Routes Layer                             │
│  (HTTP Handling & Request Routing)                               │
│  - /api/auth (routes/auth.js)                                   │
│  - /api/content (routes/content.js)                             │
│  - /api/upload (routes/upload.js)                               │
│  - /api/files (routes/files.js)                                 │
├─────────────────────────────────────────────────────────────────┤
│                      Controllers Layer                           │
│  (Business Logic)                                                │
│  - AuthController (controllers/authController.js)               │
│  - ContentController (controllers/contentController.js)         │
│  - UploadController (controllers/uploadController.js)           │
│  - FilesController (controllers/filesController.js)             │
├─────────────────────────────────────────────────────────────────┤
│                        Models Layer                              │
│  (Data Schema & Validation)                                      │
│  - User (models/User.js)                                         │
│  - Content (models/Content.js)                                   │
├─────────────────────────────────────────────────────────────────┤
│                    MongoDB Database                              │
│              (MongoDB Atlas + GridFS)                            │
└─────────────────────────────────────────────────────────────────┘
```

## Directory Structure

```
server/
├── src/
│   ├── config/
│   │   └── database.js          # MongoDB connection & GridFS initialization
│   │
│   ├── controllers/
│   │   ├── authController.js    # Authentication logic
│   │   ├── contentController.js # Content management logic
│   │   ├── uploadController.js  # File upload logic
│   │   └── filesController.js   # File download/delete logic
│   │
│   ├── middleware/
│   │   └── auth.js              # JWT token verification
│   │
│   ├── models/
│   │   ├── User.js              # User schema with bcryptjs hashing
│   │   └── Content.js           # Content schema for page sections
│   │
│   ├── routes/
│   │   ├── auth.js              # Auth endpoints
│   │   ├── content.js           # Content endpoints
│   │   ├── upload.js            # Upload endpoints
│   │   └── files.js             # File management endpoints
│   │
│   ├── utils/
│   │   └── errorHandler.js      # Error handling & tryCatch wrapper
│   │
│   └── server.js                # Main application entry point
│
├── .env                         # Environment configuration
├── package.json                 # Dependencies
└── docs/
    └── CMS_PLAN.md             # Detailed CMS plan
```

## Component Details

### 1. Routes Layer (`src/routes/`)

Routes handle **HTTP requests and responses only**. They delegate business logic to controllers.

**Features:**
- Clean, minimal route definitions
- Error handling via `tryCatch()` wrapper
- Proper HTTP status codes
- Request validation in controllers, not routes

**Files:**
- `auth.js` - Login, token verification, admin creation
- `content.js` - Get/update content sections
- `upload.js` - Multer configuration + file upload
- `files.js` - File download, deletion, listing

### 2. Controllers Layer (`src/controllers/`)

Controllers contain **all business logic** and interact with models.

#### AuthController
```javascript
static async login(req, res)           // Email/password authentication
static async verifyToken(req, res)     // Token validation
static async createDefaultAdmin(req, res) // Seed admin user
```

#### ContentController
```javascript
static async getAllContent()           // Fetch all content
static async getSection(section)       // Get specific section
static async updateSection(section, data) // Update section
static async getDashboardStats()       // Content statistics
```

#### UploadController
```javascript
static async uploadFile(req, res)      // Upload to GridFS
static async downloadFile(req, res)    // Download from GridFS
static async getFileInfo(req, res)     // Get file metadata
static async deleteFile(req, res)      // Delete from GridFS
```

#### FilesController
```javascript
static async downloadFile(req, res)    // Stream file download
static async deleteFile(req, res)      // Remove file
static async getFileInfo(req, res)     // File metadata
static async listFiles(req, res)       // List files with pagination
```

### 3. Models Layer (`src/models/`)

Models define **data schemas and structure** with Mongoose.

#### User Model
```javascript
{
  email: String (unique),
  passwordHash: String,
  role: String (admin|editor|viewer),
  lastLogin: Date,
  createdAt: Date,
  updatedAt: Date
}
```

**Methods:**
- `comparePassword(password)` - Verify password against hash

#### Content Model
```javascript
{
  hero: {
    title: String,
    subtitle: String,
    backgroundImageId: ObjectId
  },
  feature1: {
    title: String,
    description: String,
    imageId: ObjectId
  },
  feature2: { ... },
  band: {
    title: String,
    subtitle: String,
    imageId: ObjectId,
    features: [{ title, description }]
  },
  contact: {
    email: String,
    support: String,
    social: String
  }
}
```

### 4. Middleware Layer (`src/middleware/`)

**JWT Verification Middleware**
- Validates Authorization header
- Extracts and verifies JWT token
- Attaches decoded user to `req.user`
- Handles token expiration

### 5. Utilities (`src/utils/`)

**Error Handler**
```javascript
class AppError {
  constructor(message, statusCode)
  toString()
}

handleError(error)    // Convert errors to standard response
tryCatch(fn)          // Async error wrapper for controllers
```

**Benefits:**
- Consistent error responses
- Automatic error type detection
- Proper HTTP status codes
- Detailed error logging

### 6. Configuration (`src/config/`)

**Database Configuration**
- MongoDB connection with Mongoose
- GridFS bucket initialization
- Connection pooling
- Error handling

## Data Flow

### Authentication Flow
```
User (Client)
    ↓ POST /api/auth/login { email, password }
Routes (auth.js)
    ↓ tryCatch(AuthController.login)
Controller (authController.js)
    ↓ Compare password, generate JWT
MongoDB (User collection)
    ↓ Updated lastLogin
Response { token, user }
    ↑
User (Client)
```

### Content Management Flow
```
Admin (Client)
    ↓ POST /api/content/hero { ...data }
Routes (content.js)
    ↓ verifyToken → tryCatch(ContentController.updateSection)
Middleware (auth.js)
    ↓ Verify JWT, populate req.user
Controller (contentController.js)
    ↓ Update MongoDB document
MongoDB (Content collection)
    ↓ Save changes
Response { success, data }
    ↑
Admin (Client)
```

### File Upload Flow
```
Admin (Client)
    ↓ POST /api/upload { file, section }
Routes (upload.js)
    ↓ Multer → verifyToken → tryCatch(UploadController.uploadFile)
Middleware (auth.js)
    ↓ Verify JWT
Multer
    ↓ Parse multipart/form-data, buffer file
Controller (uploadController.js)
    ↓ Create GridFS upload stream
GridFS (MongoDB)
    ↓ Store file in chunks
Response { fileId, url }
    ↑
Admin (Client)
```

## API Endpoints

### Authentication
- **POST** `/api/auth/login` - User login
- **POST** `/api/auth/verify` - Verify token (auth required)
- **POST** `/api/auth/admin` - Create admin user

### Content Management
- **GET** `/api/content` - Get all content
- **GET** `/api/content/:section` - Get section
- **POST** `/api/content/:section` - Update section (auth required)
- **GET** `/api/content/dashboard/stats` - Dashboard stats (auth required)

### File Management
- **POST** `/api/upload` - Upload file (auth required)
- **GET** `/api/upload/:fileId` - Download file
- **GET** `/api/files/:fileId` - Download file
- **GET** `/api/files/info/:fileId` - File info (auth required)
- **DELETE** `/api/files/:fileId` - Delete file (auth required)
- **GET** `/api/files` - List files (auth required)

### System
- **GET** `/health` - Health check

## Error Handling

**Centralized error handling ensures consistent responses:**

```javascript
// Request triggers error
throw new AppError('Invalid section', 400);

// Middleware catches and formats
{
  "success": false,
  "message": "Invalid section",
  "statusCode": 400,
  "timestamp": "2024-01-15T10:30:00Z"
}
```

**Error types handled:**
- Validation errors (400)
- Authentication errors (401)
- Not found errors (404)
- Database errors (500)
- JWT token errors (401)

## Security Features

1. **Password Hashing**
   - bcryptjs with 10 salt rounds
   - Passwords never stored in plaintext

2. **JWT Authentication**
   - 24-hour token expiration
   - User role-based access control

3. **Input Validation**
   - Email format validation
   - Password requirement checking
   - File type validation in Multer

4. **CORS Protection**
   - Configurable CORS headers
   - Prevents unauthorized cross-origin requests

5. **File Security**
   - File size limits (5MB default)
   - MIME type validation
   - GridFS chunked storage prevents file corruption

## Testing the Backend

### Create Admin User
```bash
curl -X POST http://localhost:5000/api/auth/admin
```

### Login
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@bluemesh.io",
    "password": "BlueMesh@2024"
  }'
```

### Get Content
```bash
curl http://localhost:5000/api/content
```

### Update Content (requires token)
```bash
curl -X POST http://localhost:5000/api/content/hero \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "New Title",
    "subtitle": "New Subtitle"
  }'
```

### Upload File (requires token)
```bash
curl -X POST http://localhost:5000/api/upload \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -F "file=@image.jpg" \
  -F "section=hero"
```

## Environment Variables

```
NODE_ENV=development
PORT=5000
MONGODB_URI=mongodb+srv://user:password@cluster.mongodb.net/database
JWT_SECRET=your-secret-key
ADMIN_EMAIL=admin@bluemesh.io
ADMIN_PASSWORD=SecurePassword123
MAX_IMAGE_SIZE=5242880
GRIDFS_BUCKET_NAME=uploads
```

## Benefits of MVC Architecture

✅ **Separation of Concerns** - Routes, controllers, and models are independent
✅ **Testability** - Controllers can be tested in isolation
✅ **Maintainability** - Clear structure makes code easy to understand
✅ **Scalability** - Easy to add new features without affecting existing code
✅ **Reusability** - Controllers can be used by multiple routes
✅ **Error Handling** - Centralized error management
✅ **Code Organization** - Each file has a specific responsibility

## Next Steps

1. ✅ Refactor to MVC architecture - **COMPLETED**
2. Create admin panel HTML interface
3. Connect Flutter app to API
4. Write integration tests
5. Deploy to production
6. Set up CI/CD pipeline

---

**Backend Status:** ✅ Ready for Frontend Integration
