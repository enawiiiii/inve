# 🚀 INSTALLATION & RUN GUIDE

## Complete Step-by-Step Instructions to Get the System Running

---

## 📦 STEP 1: EXTRACT THE ZIP FILE

1. Extract `dress-store-complete.zip` to your desired location
2. Example locations:
   - **Windows**: `C:\Projects\dress-store`
   - **Mac/Linux**: `~/Projects/dress-store`

---

## 💻 STEP 2: INSTALL REQUIRED SOFTWARE

### Install these in order (with download links):

#### 1. Node.js (JavaScript runtime)
- **Download**: https://nodejs.org/
- **Version**: 18.x or higher (LTS recommended)
- **Installation**:
  - Download the installer for your OS
  - Run installer
  - Follow installation wizard
  - **IMPORTANT**: Keep all default settings
- **Verify**: Open terminal/command prompt and type:
  ```bash
  node --version
  npm --version
  ```
  Should show versions like: `v18.x.x` and `9.x.x`

#### 2. MongoDB (Database)
- **Download**: https://www.mongodb.com/try/download/community
- **Version**: 6.x or higher
- **Installation**:
  - Windows: Download MSI installer, run it
  - Mac: Use Homebrew: `brew install mongodb-community@6.0`
  - Linux: Follow instructions on MongoDB website
- **Setup**:
  - Create data directory:
    - Windows: `mkdir C:\data\db`
    - Mac/Linux: `sudo mkdir -p /data/db && sudo chown -R $USER /data/db`
- **Verify**:
  ```bash
  mongod --version
  ```

#### 3. Redis (Cache server)
- **Download**:
  - Windows: https://github.com/microsoftarchive/redis/releases (Download Redis-x64-3.0.504.msi)
  - Mac: `brew install redis`
  - Linux: `sudo apt-get install redis-server`
- **Verify**:
  ```bash
  redis-server --version
  ```

#### 4. Python (For AI features - OPTIONAL)
- **Download**: https://www.python.org/downloads/
- **Version**: 3.10 or higher
- **Installation**:
  - **CRITICAL**: Check "Add Python to PATH" during installation!
  - Windows: Run installer, check the PATH option
  - Mac/Linux: Usually pre-installed or use package manager
- **Verify**:
  ```bash
  python --version
  # or
  python3 --version
  ```

---

## ⚙️ STEP 3: SETUP BACKEND

Open terminal/command prompt:

```bash
# Navigate to project folder
cd dress-store-complete

# Go to server folder
cd server

# Install all dependencies (this takes 2-3 minutes)
npm install

# Create environment file from example
# Windows:
copy .env.example .env

# Mac/Linux:
cp .env.example .env
```

**Edit the .env file:**
- Open `server/.env` in any text editor (Notepad, VS Code, etc.)
- Change `JWT_SECRET` to any random string, for example:
  ```
  JWT_SECRET=MySecretKey123456!@#
  ```
- Save the file

---

## 🎨 STEP 4: SETUP FRONTEND

Open a **NEW** terminal window:

```bash
# Navigate to project folder
cd dress-store-complete

# Go to client folder
cd client

# Install all dependencies (this takes 2-3 minutes)
npm install
```

---

## 🤖 STEP 5: SETUP AI SERVICES (OPTIONAL - Can skip for now)

If you want AI features, open a **NEW** terminal window:

```bash
# Navigate to project folder
cd dress-store-complete

# Go to ai-services folder
cd ai-services

# Create virtual environment
python -m venv venv

# Activate virtual environment
# Windows:
venv\Scripts\activate

# Mac/Linux:
source venv/bin/activate

# Install Python packages (takes 5-10 minutes)
pip install -r requirements.txt
```

---

## ▶️ STEP 6: START ALL SERVICES

You need **4 separate terminal windows**. Keep them all open!

### Terminal 1: Start MongoDB

```bash
# Windows:
"C:\Program Files\MongoDB\Server\6.0\bin\mongod.exe" --dbpath C:\data\db

# Mac:
mongod --dbpath /usr/local/var/mongodb

# Linux:
mongod --dbpath /data/db
```

**Wait for**: "Waiting for connections on port 27017"

---

### Terminal 2: Start Redis

```bash
# Windows:
redis-server

# Mac:
brew services start redis
# Or if that doesn't work:
redis-server

# Linux:
redis-server
```

**Wait for**: "Ready to accept connections"

---

### Terminal 3: Start Backend API

```bash
# Navigate to server folder
cd dress-store-complete/server

# Start the server
npm run dev
```

**Wait for**: "Server running in development mode on port 5000"

---

### Terminal 4: Start Frontend

```bash
# Navigate to client folder
cd dress-store-complete/client

# Start the frontend
npm run dev
```

**Wait for**: 
```
  ➜  Local:   http://localhost:3000/
```

---

### Terminal 5: Start AI Services (OPTIONAL)

```bash
# Navigate to ai-services folder
cd dress-store-complete/ai-services

# Activate virtual environment first!
# Windows: venv\Scripts\activate
# Mac/Linux: source venv/bin/activate

# Start AI services
python main.py
```

**Wait for**: "Application startup complete"

---

## 🌐 STEP 7: OPEN THE APPLICATION

1. Open your web browser
2. Go to: **http://localhost:3000**
3. You should see the application loading

---

## 👤 STEP 8: CREATE FIRST ADMIN ACCOUNT

Since the database is empty, you need to create an admin user.

### Option A: Using Postman (Recommended)

1. Download Postman: https://www.postman.com/downloads/
2. Open Postman
3. Create new POST request:
   - URL: `http://localhost:5000/api/v1/auth/register`
   - Body → raw → JSON
   - Paste this:
   ```json
   {
     "employeeId": "ADMIN-001",
     "firstName": "Admin",
     "lastName": "User",
     "email": "admin@store.com",
     "password": "Admin123!",
     "role": "admin",
     "position": "Administrator"
   }
   ```
4. Click **Send**
5. You should get a success response

### Option B: Using cURL (Command Line)

Open terminal and run:

```bash
curl -X POST http://localhost:5000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d "{\"employeeId\":\"ADMIN-001\",\"firstName\":\"Admin\",\"lastName\":\"User\",\"email\":\"admin@store.com\",\"password\":\"Admin123!\",\"role\":\"admin\",\"position\":\"Administrator\"}"
```

### Option C: Using Browser Console

1. Go to http://localhost:3000
2. Press F12 to open Developer Console
3. Go to "Console" tab
4. Paste this and press Enter:
```javascript
fetch('http://localhost:5000/api/v1/auth/register', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    employeeId: "ADMIN-001",
    firstName: "Admin",
    lastName: "User",
    email: "admin@store.com",
    password: "Admin123!",
    role: "admin",
    position: "Administrator"
  })
}).then(r => r.json()).then(console.log)
```

---

## 🔐 STEP 9: LOGIN TO THE SYSTEM

1. Go to: **http://localhost:3000**
2. You should see the dashboard (since login isn't implemented yet, it shows directly)
3. For full login functionality, you would use:
   - **Email**: admin@store.com
   - **Password**: Admin123!

---

## ✅ SUCCESS!

You should now see the dashboard with charts and data!

---

## 🆘 TROUBLESHOOTING

### Problem: "node: command not found"
**Solution**: Node.js not installed properly
- Reinstall Node.js
- Make sure to restart terminal after installation

### Problem: "npm install" fails
**Solution**: 
```bash
# Clear npm cache
npm cache clean --force

# Try again
npm install
```

### Problem: MongoDB won't start
**Solution**: 
```bash
# Make sure data directory exists
# Windows:
mkdir C:\data\db

# Mac/Linux:
sudo mkdir -p /data/db
sudo chown -R $USER /data/db
```

### Problem: "Port 5000 already in use"
**Solution**: Another app is using that port
```bash
# Windows - Find and kill process:
netstat -ano | findstr :5000
taskkill /PID <PID_NUMBER> /F

# Mac/Linux - Find and kill process:
lsof -ti:5000 | xargs kill -9
```

### Problem: Frontend won't start
**Solution**:
```bash
# Delete node_modules and reinstall
cd client
rm -rf node_modules package-lock.json
npm install
npm run dev
```

### Problem: Can't create admin account
**Solution**: Make sure backend is running
```bash
# Check if backend is running:
curl http://localhost:5000/api/v1/health

# Should return: {"success":true,"message":"Server is running"...}
```

### Problem: Redis error
**Solution**: Make sure Redis is running
```bash
# Test Redis:
redis-cli ping

# Should return: PONG
```

---

## 📁 WHAT'S INCLUDED

After setup, you have:
- ✅ Backend API running on http://localhost:5000
- ✅ Frontend app running on http://localhost:3000
- ✅ MongoDB database running on port 27017
- ✅ Redis cache running on port 6379
- ✅ AI services on http://localhost:8000 (if installed)

---

## 🎯 TESTING THE SYSTEM

### Test Backend API:
```bash
curl http://localhost:5000/api/v1/health
```

### Test Frontend:
Open browser: http://localhost:3000

### Test MongoDB:
```bash
mongosh
show dbs
```

### Test Redis:
```bash
redis-cli ping
```

---

## 📞 NEXT STEPS

1. ✅ Explore the dashboard at http://localhost:3000
2. ✅ Read the documentation files:
   - README.md - Project overview
   - QUICK_START.md - Quick reference
   - API_DOCUMENTATION.md - API details
3. ✅ Add sample data (products, employees, etc.)
4. ✅ Customize for your needs

---

## 🔄 STOPPING THE SERVICES

When you're done:

1. **MongoDB**: Press `Ctrl + C` in MongoDB terminal
2. **Redis**: Press `Ctrl + C` in Redis terminal (or `brew services stop redis` on Mac)
3. **Backend**: Press `Ctrl + C` in backend terminal
4. **Frontend**: Press `Ctrl + C` in frontend terminal

---

## 🔄 RESTARTING LATER

Next time you want to run the system:

1. Start MongoDB (Terminal 1)
2. Start Redis (Terminal 2)
3. Start Backend: `cd server && npm run dev`
4. Start Frontend: `cd client && npm run dev`

That's it! The system will remember everything.

---

## 📚 DOCUMENTATION

All documentation is in the project folder:
- **README.md** - Complete project overview
- **QUICK_START.md** - Quick setup guide
- **SYSTEM_ARCHITECTURE.md** - Technical design
- **DATABASE_SCHEMA.md** - Database structure
- **API_DOCUMENTATION.md** - Complete API reference
- **DEPLOYMENT_GUIDE.md** - Production deployment

---

## 💡 TIPS

- Keep all 4 terminal windows open while using the system
- Check terminal output if something doesn't work
- The first setup takes longer (10-15 minutes)
- After first setup, starting takes only 1-2 minutes
- Use VS Code for editing files (free download: https://code.visualstudio.com/)

---

**Good Luck! 🚀**

If you need help, check the error messages in the terminal windows - they usually tell you what's wrong!
