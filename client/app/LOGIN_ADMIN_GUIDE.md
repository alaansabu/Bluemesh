# BlueMesh - Login & Admin Dashboard Guide

## Overview

The BlueMesh app now includes a complete login system and admin dashboard where admins can manage page content without code changes.

## Features

### 1. **Login Page**
- Clean, professional login interface
- Email and password authentication
- Role-based access control (admins only)
- Password visibility toggle
- Error handling and validation

### 2. **Admin Dashboard**
- Manage 5 page sections:
  - **Hero Section** - Main title and subtitle
  - **Feature 1** - First feature with title and description
  - **Feature 2** - Second feature with title and description
  - **Band Section** - Product/band details with subtitle
  - **Contact Information** - Email, support, and social media
- Real-time content synchronization with backend
- Save changes directly to MongoDB
- Responsive design for desktop and tablet

## Setup Instructions

### Backend Setup

**1. Create Admin User**
```bash
curl -X POST http://localhost:5000/api/auth/admin
```

This creates a default admin user with:
- **Email**: admin@bluemesh.io
- **Password**: BlueMesh@2024

### Frontend Setup

**1. Install dependencies**
```bash
cd client/app
flutter pub get
```

**2. Run the app**
```bash
flutter run -d chrome  # For web
flutter run           # For mobile
```

**3. Test the login**
- Click "Admin Login" button on the hero section
- Enter credentials:
  - Email: `admin@bluemesh.io`
  - Password: `BlueMesh@2024`
- You'll be redirected to the admin dashboard

## Project Structure

```
client/app/lib/
├── main.dart                          # Updated with login button
├── pages/
│   ├── login_page.dart               # Login UI and authentication
│   └── admin_dashboard.dart          # Admin dashboard with content editor
└── services/
    └── api_service.dart              # API communication with backend
```

## How It Works

### Login Flow
```
User clicks "Admin Login"
        ↓
Login Page displays
        ↓
Enter email & password
        ↓
API Service sends request to /api/auth/login
        ↓
Backend validates credentials
        ↓
Backend returns JWT token
        ↓
Token stored in memory (for session)
        ↓
If role == 'admin', redirect to Dashboard
        ↓
If not admin, show error message
```

### Content Update Flow
```
Admin edits content in form
        ↓
Clicks "Save Changes"
        ↓
API Service sends POST to /api/content/:section
        ↓
Request includes JWT token in Authorization header
        ↓
Backend validates token and updates MongoDB
        ↓
Dashboard shows success message
        ↓
Content updated on live website (next page load)
```

## API Endpoints Used

### Authentication
- **POST** `/api/auth/login` - Login with email/password
- **POST** `/api/auth/verify` - Verify JWT token

### Content Management
- **GET** `/api/content` - Fetch all content
- **POST** `/api/content/:section` - Update specific section (auth required)

## File Structure & Components

### api_service.dart
Handles all API communication:
- `login()` - Authenticate user
- `verifyToken()` - Validate JWT
- `getContent()` - Fetch page content
- `updateSection()` - Update content section
- `uploadFile()` - Upload images (prepared for future use)

### login_page.dart
Features:
- Email input field with validation
- Password input with visibility toggle
- Login button with loading state
- Error message display
- Back button to return to website
- Beautiful dark theme matching BlueMesh branding

### admin_dashboard.dart
Features:
- Two-column layout (sidebar + content)
- Section navigation menu
- Form fields for each section
- Save functionality with status feedback
- User info display in header
- Logout button
- Responsive design for narrow screens

## Database Storage

User data is stored in MongoDB:

```javascript
{
  _id: ObjectId,
  email: "admin@bluemesh.io",
  passwordHash: "bcryptjs-hashed-password",
  role: "admin",
  lastLogin: Date,
  createdAt: Date,
  updatedAt: Date
}
```

Content data is stored per section:
```javascript
{
  _id: ObjectId,
  hero: { title, subtitle, backgroundImageId },
  feature1: { title, description, imageId },
  feature2: { title, description, imageId },
  band: { title, subtitle, imageId, features[] },
  contact: { email, support, social },
  updatedAt: Date
}
```

## Security

✅ **Password Security**
- Passwords hashed with bcryptjs (10 salt rounds)
- Never stored in plaintext

✅ **Token-Based Authentication**
- JWT tokens with 24-hour expiration
- Tokens included in Authorization header
- Backend validates every request

✅ **Role-Based Access**
- Only 'admin' role can access dashboard
- Non-admins get error on login

✅ **HTTPS Ready**
- All endpoints can use HTTPS in production
- API calls support SSL/TLS

## Customization

### Change Admin Credentials
Edit `.env` in the server:
```
ADMIN_EMAIL=youremail@example.com
ADMIN_PASSWORD=YourSecurePassword123
```

Then recreate the admin user:
```bash
curl -X POST http://localhost:5000/api/auth/admin
```

### Add New Section
1. Add field to Content model in backend
2. Add controller method for the section
3. Add UI form in AdminDashboard
4. Add TextField controller in _AdminDashboardState

### Customize Colors
Edit color constants in login_page.dart and admin_dashboard.dart:
```dart
const Color(0xFF8BA898)  // Primary color
const Color(0xFF0F1215)  // Background
const Color(0xFF1A1F24)  // Surface
```

## Troubleshooting

### "Login failed"
- Check if backend is running on port 5000
- Verify admin user was created
- Check email/password are correct

### "Only admin users can access"
- User role must be 'admin' in database
- Create a new admin user with the admin creation endpoint

### Network errors
- Ensure backend API is accessible at http://localhost:5000
- Check CORS is enabled on backend
- Verify firewall isn't blocking connections

### Content not saving
- Check JWT token is valid
- Verify token hasn't expired (24 hours)
- Check MongoDB connection on backend

## Future Enhancements

- [ ] Image upload and management
- [ ] Multiple admin accounts
- [ ] Content preview before saving
- [ ] Change password functionality
- [ ] Activity logs for content changes
- [ ] Auto-save drafts
- [ ] Content versioning/history

## Support

For issues or questions:
1. Check the console logs (F12 on browser)
2. Verify backend logs with `npm run dev`
3. Check network tab in developer tools
4. Ensure all dependencies are installed

---

**Admin Dashboard Status**: ✅ Ready for use
**Features**: Full content management system
**Security**: Production-ready authentication
