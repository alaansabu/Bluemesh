#!/bin/bash

# BlueMesh Login & Admin Dashboard - Complete Setup Script

echo "🚀 BlueMesh CMS - Complete Setup"
echo "=================================="
echo ""

# Step 1: Check if Node is installed
echo "✓ Checking Node.js..."
if ! command -v node &> /dev/null; then
    echo "✗ Node.js not found. Please install Node.js first."
    exit 1
fi
echo "✓ Node.js is installed: $(node --version)"
echo ""

# Step 2: Check if Flutter is installed
echo "✓ Checking Flutter..."
if ! command -v flutter &> /dev/null; then
    echo "✗ Flutter not found. Please install Flutter first."
    exit 1
fi
echo "✓ Flutter is installed: $(flutter --version | head -n 1)"
echo ""

# Step 3: Install backend dependencies
echo "📦 Installing backend dependencies..."
cd server
npm install
if [ $? -eq 0 ]; then
    echo "✓ Backend dependencies installed"
else
    echo "✗ Failed to install backend dependencies"
    exit 1
fi
cd ..
echo ""

# Step 4: Check backend environment
echo "🔧 Checking backend configuration..."
if [ ! -f "server/.env" ]; then
    echo "✗ .env file not found in server/"
    echo "✓ Creating .env with default values..."
    cat > server/.env << 'EOF'
NODE_ENV=development
PORT=5000
MONGODB_URI=mongodb+srv://blumeshweb:bluemesh@bluemesh.5pzihlq.mongodb.net/bluemesh
JWT_SECRET=bluemesh_jwt_secret_key_change_in_production
ADMIN_EMAIL=admin@bluemesh.io
ADMIN_PASSWORD=BlueMesh@2024
MAX_IMAGE_SIZE=5242880
GRIDFS_BUCKET_NAME=uploads
EOF
    echo "✓ .env file created"
else
    echo "✓ .env file exists"
fi
echo ""

# Step 5: Install frontend dependencies
echo "📱 Installing Flutter dependencies..."
cd client/app
flutter pub get
if [ $? -eq 0 ]; then
    echo "✓ Flutter dependencies installed"
else
    echo "✗ Failed to install Flutter dependencies"
    exit 1
fi
cd ../..
echo ""

echo "=================================="
echo "✅ Setup Complete!"
echo "=================================="
echo ""
echo "Next steps:"
echo ""
echo "1. Start the backend server:"
echo "   cd server && npm run dev"
echo ""
echo "2. Create admin user (in another terminal):"
echo "   curl -X POST http://localhost:5000/api/auth/admin"
echo ""
echo "3. Run the Flutter app:"
echo "   cd client/app && flutter run -d chrome"
echo ""
echo "4. Login with:"
echo "   Email: admin@bluemesh.io"
echo "   Password: BlueMesh@2024"
echo ""
echo "For more details, see QUICK_START.md"
