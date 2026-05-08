# 🚀 Quick Start - Login & Admin Dashboard

## 1. Start the Backend Server

```bash
cd server
npm run dev
```

You should see:
```
✅ MongoDB Connected Successfully
✅ GridFS Bucket Initialized
🎉 BlueMesh CMS Server Started
```

## 2. Create Admin User

In a new terminal:
```bash
curl -X POST http://localhost:5000/api/auth/admin
```

Response:
```json
{
  "success": true,
  "message": "Default admin user created",
  "email": "admin@bluemesh.io"
}
```

## 3. Install Flutter Dependencies

```bash
cd client/app
flutter pub get
```

## 4. Run the Flutter App

For **Web**:
```bash
flutter run -d chrome
```

For **Mobile/Emulator**:
```bash
flutter run
```

## 5. Test the Login

1. Look for the **"Admin Login"** button in the hero section
2. Click it to go to login page
3. Enter credentials:
   - **Email**: admin@bluemesh.io
   - **Password**: BlueMesh@2024
4. You'll see the admin dashboard

## 6. Manage Content

In the dashboard, you can edit:
- **Hero Section** - Title and subtitle
- **Feature 1** - Feature title and description
- **Feature 2** - Feature title and description  
- **Band Section** - Product details
- **Contact** - Email, support, social media

Click "Save Changes" to update the website instantly!

## 📝 Default Admin Credentials

```
Email:    admin@bluemesh.io
Password: BlueMesh@2024
```

## 🔑 Change Admin Password

Edit `.env` in `/server`:
```
ADMIN_EMAIL=youremail@example.com
ADMIN_PASSWORD=NewPassword123
```

Then create the new admin:
```bash
curl -X POST http://localhost:5000/api/auth/admin
```

## ✅ Verify Everything Works

**Backend API Health Check**:
```bash
curl http://localhost:5000/health
```

Should return:
```json
{
  "status": "Server is running",
  "mongodb": "Connected",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

**Get Content**:
```bash
curl http://localhost:5000/api/content
```

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| "Connection refused" | Make sure backend is running with `npm run dev` |
| "Login failed" | Check email/password, ensure admin user created |
| "Only admin users" | User role must be 'admin' in database |
| "Network error" | Check backend is on localhost:5000 |
| App crashes | Run `flutter pub get` and rebuild |

## 📁 File Locations

- **Backend**: `/server/src/`
- **Frontend**: `/client/app/lib/`
- **Login page**: `/client/app/lib/pages/login_page.dart`
- **Admin dashboard**: `/client/app/lib/pages/admin_dashboard.dart`
- **API service**: `/client/app/lib/services/api_service.dart`

## 🎯 Next Steps

1. ✅ Login with default credentials
2. ✅ Edit some content
3. ✅ See changes reflected on website
4. ✅ Create additional admin users (if needed)
5. ✅ Deploy to production

---

**Status**: ✅ Complete and Ready!
