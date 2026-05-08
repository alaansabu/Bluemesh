# BlueMesh CMS System - Complete Plan

## Overview
A content management system that allows dynamic updates to all frontend content (text, images, contact info) without redeploying the Flutter web app.

---

## Architecture

### Frontend (Flutter Web) - Dynamic Content Consumer
```
Landing Page
├─ Hero Section (title, subtitle, image URL from CMS)
├─ Feature Section 1 (title, description, image URL)
├─ Feature Section 2 (title, description, image URL)
├─ Band Section (product info, features from CMS)
├─ Contact Section (email, support info from CMS)
└─ Newsletter endpoint (from CMS)
```

**Key Feature**: Single API call at startup loads ALL content
```
GET http://localhost:5000/api/content
↓
Returns JSON with all page content
↓
App renders dynamically
```

---

## Backend Architecture (Node.js + Express)

### Directory Structure
```
/server
├─ docs/
│  └─ CMS_PLAN.md (this file)
├─ src/
│  ├─ server.js (main entry point)
│  ├─ routes/
│  │  ├─ auth.js (login/JWT)
│  │  ├─ content.js (GET/POST/DELETE content)
│  │  └─ upload.js (image uploads with GridFS)
│  ├─ middleware/
│  │  └─ auth.js (JWT verification)
│  ├─ models/
│  │  ├─ Content.js (MongoDB schema)
│  │  ├─ User.js (MongoDB schema)
│  │  └─ GridFS.js (GridFS bucket initialization)
│  └─ controllers/
│     └─ contentController.js
├─ public/
│  └─ admin/ (admin panel HTML)
├─ package.json
└─ .env (environment variables)
```

---

## Database Schema (MongoDB)

### Collection: content
```json
{
  "_id": ObjectId,
  "section": "hero",
  "key": "title",
  "value": "BlueMesh",
  "imageUrl": "/uploads/hero.jpg",
  "createdAt": ISODate("2026-05-08T10:00:00Z"),
  "updatedAt": ISODate("2026-05-08T10:00:00Z")
}
```

**Example Documents:**
```json
[
  {
    "_id": ObjectId("..."),
    "section": "hero",
    "key": "title",
    "value": "BlueMesh",
    "imageUrl": "/uploads/hero.jpg",
    "createdAt": ISODate("2026-05-08T10:00:00Z"),
    "updatedAt": ISODate("2026-05-08T10:00:00Z")
  },
  {
    "_id": ObjectId("..."),
    "section": "hero",
    "key": "subtitle",
    "value": "Connected When It Counts",
    "imageUrl": null,
    "createdAt": ISODate("2026-05-08T10:00:00Z"),
    "updatedAt": ISODate("2026-05-08T10:00:00Z")
  },
  {
    "_id": ObjectId("..."),
    "section": "feature1",
    "key": "title",
    "value": "Connected When It Counts",
    "imageUrl": "/uploads/feature1.jpg",
    "createdAt": ISODate("2026-05-08T10:00:00Z"),
    "updatedAt": ISODate("2026-05-08T10:00:00Z")
  }
]
```

### Collection: users
```json
{
  "_id": ObjectId,
  "email": "admin@bluemesh.io",
  "passwordHash": "$2b$10$...",
  "role": "admin",
  "createdAt": ISODate("2026-05-08T10:00:00Z")
}
```

### Collection: images (GridFS Metadata)
```json
{
  "_id": ObjectId,
  "filename": "hero-1625097600000.jpg",
  "contentType": "image/jpeg",
  "uploadDate": ISODate("2026-05-08T10:00:00Z"),
  "section": "hero",
  "size": 2048576,
  "md5": "abc123def456...",
  "metadata": {
    "section": "hero",
    "uploadedBy": "admin@bluemesh.io"
  }
}
```

**Note:** GridFS stores file chunks in `fs.files` and `fs.chunks` collections automatically.

---

## REST API Endpoints

### Public Endpoints (No Auth Required)

#### 1. Get All Content
```
GET /api/content
Response:
{
  "hero": {
    "title": "BlueMesh",
    "subtitle": "Connected When It Counts",
    "imageUrl": "/uploads/hero.jpg"
  },
  "feature1": {
    "title": "Connected When It Counts",
    "description": "...",
    "imageUrl": "/uploads/feature1.jpg"
  },
  "band": {...},
  "contact": {...}
}
```

#### 2. Get Specific Section
```
GET /api/content/hero
Response:
{
  "title": "BlueMesh",
  "subtitle": "Connected When It Counts",
  "imageUrl": "/uploads/hero.jpg"
}
```

---

### Protected Endpoints (JWT Required)

#### 1. Admin Login
```
POST /api/auth/login
Body: { "email": "admin@bluemesh.io", "password": "your_password" }
Response: { "token": "eyJhbGciOiJIUzI1NiIs..." }
```

#### 2. Update Content
```
POST /api/content/:section
Headers: { "Authorization": "Bearer <token>" }
Body: {
  "key": "title",
  "value": "New Title"
}
Response: { "success": true, "updated": {...} }
```

#### 3. Upload Image (GridFS)
```
POST /api/upload
Headers: { "Authorization": "Bearer <token>" }
Body: FormData with file
Response: { 
  "success": true, 
  "fileId": "507f1f77bcf86cd799439011",
  "filename": "hero-1625097600000.jpg",
  "url": "/api/files/507f1f77bcf86cd799439011"
}
```

#### 4. Delete Content
```
DELETE /api/content/:section/:key
Headers: { "Authorization": "Bearer <token>" }
Response: { "success": true, "deleted": true }
```

#### 5. Download Image from GridFS
```
GET /api/files/:fileId
Response: Image binary data (streamed from MongoDB GridFS)
```

#### 6. Admin Dashboard Stats
```
GET /api/admin/dashboard
Headers: { "Authorization": "Bearer <token>" }
Response: {
  "totalUpdates": 24,
  "lastUpdate": "2026-05-08T10:30:00Z",
  "sections": ["hero", "feature1", "feature2", "band", "contact"],
  "totalImages": 5,
  "totalStorageUsed": "25.5 MB"
}
```

---

## Admin Panel (Simple HTML)

### Login Page (`public/admin/login.html`)
```html
<form onsubmit="handleLogin(event)">
  <input type="email" placeholder="Admin Email" required>
  <input type="password" placeholder="Password" required>
  <button type="submit">Login</button>
</form>
```

### Dashboard (`public/admin/dashboard.html`)
```html
<!-- Sidebar with sections -->
<div class="sidebar">
  <button onclick="selectSection('hero')">Hero</button>
  <button onclick="selectSection('feature1')">Feature 1</button>
  <button onclick="selectSection('band')">Band</button>
  <button onclick="selectSection('contact')">Contact</button>
</div>

<!-- Content Editor -->
<div class="editor">
  <h2 id="sectionTitle">Hero Section</h2>
  
  <!-- Text Fields -->
  <label>Title</label>
  <input type="text" id="fieldTitle" placeholder="Enter title">
  
  <label>Subtitle</label>
  <input type="text" id="fieldSubtitle" placeholder="Enter subtitle">
  
  <!-- Image Upload -->
  <label>Image</label>
  <input type="file" id="imageUpload" accept="image/*">
  <button onclick="uploadImage()">Upload Image</button>
  
  <!-- Preview -->
  <img id="imagePreview" src="" style="max-width: 300px">
  
  <!-- Save -->
  <button onclick="saveChanges()">Save Changes</button>
</div>
```

---

## Image Storage with GridFS

**Why GridFS?**
- Store images directly in MongoDB (no separate file system needed)
- Automatic chunking for large files (max chunk: 16MB, files can be much larger)
- Version control - keep upload history
- Easy backup with database backups
- Works seamlessly with cloud MongoDB (Atlas)
- No need to manage separate file server

**How it works:**
1. Client uploads image via `/api/upload`
2. Express receives file via Multer
3. File stored in MongoDB using GridFS (splits into ~255KB chunks by default)
4. File metadata stored in `fs.files` collection
5. File chunks stored in `fs.chunks` collection
6. Frontend receives file ID and can retrieve via `/api/files/:fileId`

**Collections Created Automatically:**
- `uploads.files` - File metadata (filename, contentType, uploadDate, size, etc.)
- `uploads.chunks` - File content chunks (n: chunk number, data: binary)

**Example Usage in Code:**
```javascript
// Upload
const bucket = new mongodb.GridFSBucket(db, { bucketName: 'uploads' });
bucket.openUploadStream('hero-image.jpg').pipe(response);

// Download
bucket.openDownloadStream(fileId).pipe(response);

// Delete
bucket.delete(fileId);
```

### Frontend Startup
```
1. Flutter App Launches
   ↓
2. Makes GET /api/content call
   ↓
3. Receives JSON with all content
   ↓
4. Renders all pages with dynamic values
   ↓
5. No hardcoded text - everything from CMS
```

### Admin Update Flow
```
1. Admin logs in with email/password
   ↓
2. Gets JWT token (valid 24 hours)
   ↓
3. Edits text field → POST /api/content/hero
   ↓
4. Uploads image → POST /api/upload
   ↓
5. Server updates database & returns new image URL
   ↓
6. Admin sees preview of changes
   ↓
7. Saves - database updated
   ↓
8. Next time user opens app → fetches latest content
```

---

## Implementation Steps

### Phase 1: Backend Setup
- [ ] Initialize Node.js project (`npm init`)
- [ ] Install dependencies (express, mongoose, jsonwebtoken, multer, multer-gridfs-storage, cors, bcryptjs)
- [ ] Create basic Express server
- [ ] Connect to MongoDB
- [ ] Initialize GridFS bucket for image storage
- [ ] Create Mongoose schemas (Content, User)
- [ ] Create sample data

### Phase 2: API Endpoints
- [ ] GET /api/content (public)
- [ ] GET /api/content/:section (public)
- [ ] POST /api/auth/login (admin)
- [ ] POST /api/content/:section (update)
- [ ] POST /api/upload (image upload)
- [ ] DELETE /api/content/:section/:key

### Phase 3: Admin Panel
- [ ] Create login.html
- [ ] Create dashboard.html
- [ ] Add JavaScript for API calls
- [ ] Add image preview
- [ ] Add save/cancel buttons

### Phase 4: Flutter Integration
- [ ] Remove hardcoded strings
- [ ] Add http package to pubspec.yaml
- [ ] Create ApiService class
- [ ] Fetch content on app startup
- [ ] Build pages dynamically from JSON

### Phase 5: Polish
- [ ] Error handling
- [ ] Loading states
- [ ] Image caching
- [ ] Offline mode (cache content locally)
- [ ] Real-time updates (optional WebSocket)

---

## Environment Variables (.env)

```
NODE_ENV=development
PORT=5000
MONGODB_URI=mongodb://localhost:27017/bluemesh
ADMIN_EMAIL=admin@bluemesh.io
ADMIN_PASSWORD=your_secure_password
JWT_SECRET=your_jwt_secret_key
ALLOWED_IMAGE_TYPES=jpg,jpeg,png,webp
MAX_IMAGE_SIZE=5242880
GRIDFS_BUCKET_NAME=uploads
```

---

## Security Checklist

- [ ] JWT authentication on admin endpoints
- [ ] Password hashing (bcrypt)
- [ ] CORS configured properly
- [ ] File upload validation
- [ ] SQL injection prevention (parameterized queries)
- [ ] Rate limiting on login
- [ ] HTTPS in production
- [ ] Environment variables not in git

---

## Example API Response

```json
{
  "hero": {
    "title": "BlueMesh — Connected When It Counts",
    "subtitle": "Your safety companion for the trails ahead.",
    "tagline": "connected",
    "imageUrl": "http://localhost:5000/uploads/heroimage.jpg"
  },
  "feature1": {
    "title": "Connected When It Counts",
    "description": "BlueMesh keeps your group linked through mesh networking...",
    "imageUrl": "http://localhost:5000/uploads/cardimageone.jpg"
  },
  "feature2": {
    "title": "Never Lose Your Pack",
    "description": "Real-time location sharing with your group, SOS alerts...",
    "imageUrl": "http://localhost:5000/uploads/cardimag2.webp"
  },
  "band": {
    "title": "The BlueMesh Band",
    "subtitle": "Engineered for adventure. Built for safety.",
    "imageUrl": "http://localhost:5000/uploads/band.jpg",
    "features": [
      {
        "title": "Mesh Network",
        "description": "Direct device-to-device communication..."
      },
      {
        "title": "SOS Alerts",
        "description": "Instantly alert your group..."
      }
    ]
  },
  "contact": {
    "email": "hello@bluemesh.io",
    "support": "support@bluemesh.io",
    "social": "@bluemesh"
  }
}
```

---

## Next Steps

1. Review this plan
2. Create server project structure
3. Set up Express + SQLite
4. Build API endpoints
5. Create admin panel
6. Update Flutter app to use API
7. Test end-to-end

**Estimated Timeline**: 3-4 days for full implementation
