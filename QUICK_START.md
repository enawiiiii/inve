# Quick Start Guide - Dress Store Inventory Management System

## 🚀 Get Started in 10 Minutes

This guide will get your development environment up and running quickly.

---

## Prerequisites

Make sure you have installed:
- Node.js (v18 or higher) - [Download](https://nodejs.org/)
- MongoDB (v6 or higher) - [Download](https://www.mongodb.com/try/download/community)
- Redis (v6 or higher) - [Download](https://redis.io/download)
- Python (3.10 or higher) - [Download](https://www.python.org/downloads/)

---

## Step 1: Clone and Install

```bash
# Clone the repository
git clone https://github.com/yourusername/dress-store-inventory.git
cd dress-store-inventory

# Install backend dependencies
cd server
npm install
cd ..

# Install frontend dependencies
cd client
npm install
cd ..

# Install AI services dependencies
cd ai-services
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
cd ..
```

---

## Step 2: Configure Environment Variables

### Backend Configuration

Create `server/.env`:
```env
NODE_ENV=development
PORT=5000
MONGODB_URI=mongodb://localhost:27017/dress_store_inventory
REDIS_URL=redis://localhost:6379
JWT_SECRET=your_secret_key_change_this
JWT_EXPIRE=1h
AI_SERVICE_URL=http://localhost:8000
```

### Frontend Configuration

Create `client/.env`:
```env
REACT_APP_API_URL=http://localhost:5000/api/v1
```

### AI Services Configuration

Create `ai-services/.env`:
```env
MONGODB_URI=mongodb://localhost:27017/dress_store_inventory
```

---

## Step 3: Start Services

### Start MongoDB
```bash
# macOS/Linux
mongod --dbpath /path/to/data/db

# Windows
mongod --dbpath C:\data\db
```

### Start Redis
```bash
redis-server
```

### Start Backend (Terminal 1)
```bash
cd server
npm run dev
```
Server will start at: http://localhost:5000

### Start Frontend (Terminal 2)
```bash
cd client
npm run dev
```
Application will start at: http://localhost:3000

### Start AI Services (Terminal 3)
```bash
cd ai-services
source venv/bin/activate  # On Windows: venv\Scripts\activate
uvicorn api.main:app --reload
```
AI services will start at: http://localhost:8000

---

## Step 4: Create First Admin Account

### Option 1: Using cURL
```bash
curl -X POST http://localhost:5000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "employeeId": "ADMIN-001",
    "firstName": "Admin",
    "lastName": "User",
    "email": "admin@store.com",
    "password": "Admin123!",
    "role": "admin",
    "position": "System Administrator"
  }'
```

### Option 2: Using Postman
1. Open Postman
2. Create POST request to `http://localhost:5000/api/v1/auth/register`
3. Set Content-Type to `application/json`
4. Use the JSON body from Option 1
5. Click Send

---

## Step 5: Login to the System

1. Open your browser and navigate to http://localhost:3000
2. Use these credentials:
   - **Email**: admin@store.com
   - **Password**: Admin123!

---

## Step 6: Add Your First Product

### Using the Web Interface:
1. Navigate to Products page
2. Click "Add New Product"
3. Fill in the form:
   - Name: "Summer Dress"
   - Product Code: "DRS-2024-001"
   - Category: "Casual"
   - Base Price: 79.99
   - Cost Price: 45.00
   - Add at least one variation (Color + Size)
4. Click "Save Product"

### Using API:
```bash
# First, get your auth token by logging in
TOKEN="your_jwt_token_here"

curl -X POST http://localhost:5000/api/v1/products \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Summer Dress",
    "productCode": "DRS-2024-001",
    "description": "Beautiful summer dress",
    "category": "Casual",
    "brand": "Fashion Co",
    "basePrice": 79.99,
    "costPrice": 45.00,
    "supplier": {
      "name": "Textile Imports",
      "email": "contact@textiles.com"
    },
    "variations": [
      {
        "color": "Red",
        "size": "38",
        "price": 79.99,
        "stock": 15,
        "lowStockThreshold": 5
      }
    ],
    "tags": ["summer", "casual"]
  }'
```

---

## Step 7: Make Your First Sale

### Using POS Interface:
1. Navigate to POS (Point of Sale) page
2. Scan or enter barcode
3. Add items to cart
4. Enter customer information (optional)
5. Select payment method
6. Complete sale

### Using API:
```bash
# Add item to cart
curl -X POST http://localhost:5000/api/v1/sales/scan-item \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "barcode": "1234567890123",
    "quantity": 1
  }'

# Checkout
curl -X POST http://localhost:5000/api/v1/sales/checkout \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "payment": {
      "method": "cash",
      "provider": "cash"
    },
    "amountPaid": 86.39
  }'
```

---

## Step 8: Test AI Features

### Get Demand Forecast
```bash
curl -X POST http://localhost:8000/api/v1/ai/demand-forecast \
  -H "Content-Type: application/json" \
  -d '{
    "sku": "DRS-2024-001-RED-38",
    "forecastPeriod": 30
  }'
```

### Get Price Recommendation
```bash
curl -X POST http://localhost:8000/api/v1/ai/price-optimize \
  -H "Content-Type: application/json" \
  -d '{
    "sku": "DRS-2024-001-RED-38"
  }'
```

---

## Project Structure

```
dress-store-inventory/
├── server/                 # Backend (Node.js/Express)
│   ├── models/            # MongoDB models
│   ├── controllers/       # Route controllers
│   ├── routes/            # API routes
│   ├── middleware/        # Custom middleware
│   ├── services/          # Business logic
│   └── server.js          # Entry point
│
├── client/                 # Frontend (React)
│   ├── src/
│   │   ├── components/    # Reusable components
│   │   ├── pages/         # Page components
│   │   ├── store/         # Redux store
│   │   ├── services/      # API services
│   │   └── App.jsx        # Root component
│   └── public/            # Static assets
│
├── ai-services/            # AI/ML Services (Python/FastAPI)
│   ├── demand_forecasting/ # Demand prediction
│   ├── price_optimization/ # Dynamic pricing
│   ├── image_recognition/  # Product classification
│   ├── chatbot/           # AI assistant
│   └── api/               # FastAPI endpoints
│
└── docs/                   # Documentation
    ├── SYSTEM_ARCHITECTURE.md
    ├── DATABASE_SCHEMA.md
    ├── API_DOCUMENTATION.md
    └── DEPLOYMENT_GUIDE.md
```

---

## Key Features to Try

### 1. Dashboard
- View real-time sales metrics
- Check low stock alerts
- Monitor employee performance
- Analyze sales trends

### 2. Inventory Management
- Track stock levels
- Set reorder points
- Get AI-powered restock recommendations
- View stock movement history

### 3. Point of Sale
- Fast barcode scanning
- Multiple payment methods
- Customer management
- Invoice generation

### 4. Reports
- Daily/weekly/monthly sales reports
- Inventory reports
- Employee performance reports
- Export to PDF/Excel

### 5. AI Features
- Demand forecasting
- Dynamic price optimization
- Product image recognition
- Chatbot assistance

---

## Testing the System

### Run Backend Tests
```bash
cd server
npm test
```

### Run Frontend Tests
```bash
cd client
npm test
```

### Check API Health
```bash
curl http://localhost:5000/api/v1/health
```

Should return:
```json
{
  "success": true,
  "message": "Server is running",
  "mongodb": "connected",
  "redis": "connected"
}
```

---

## Default User Roles and Permissions

| Role | Permissions |
|------|------------|
| **Admin** | Full access to all features |
| **Manager** | Product, inventory, sales, reports (read/write) |
| **Sales** | POS, products (read), sales (create) |
| **Inventory Manager** | Products, inventory (full access) |

---

## Common Commands

### Backend
```bash
npm run dev          # Start development server
npm start            # Start production server
npm test             # Run tests
npm run seed         # Seed database with sample data
```

### Frontend
```bash
npm run dev          # Start development server
npm run build        # Build for production
npm run preview      # Preview production build
npm test             # Run tests
```

### AI Services
```bash
uvicorn api.main:app --reload  # Start with auto-reload
python -m pytest               # Run tests
python train_model.py          # Train ML models
```

---

## Troubleshooting

### MongoDB Connection Error
```bash
# Check if MongoDB is running
mongosh

# If not running, start it
mongod --dbpath /path/to/data/db
```

### Redis Connection Error
```bash
# Check if Redis is running
redis-cli ping

# Should return PONG
# If not, start Redis
redis-server
```

### Port Already in Use
```bash
# Find and kill process on port 5000
lsof -ti:5000 | xargs kill -9

# Or use a different port in .env
PORT=5001
```

### Dependencies Installation Failed
```bash
# Clear npm cache
npm cache clean --force

# Remove node_modules and reinstall
rm -rf node_modules package-lock.json
npm install
```

---

## Next Steps

1. ✅ **Explore the Documentation**
   - Read SYSTEM_ARCHITECTURE.md for system design
   - Check API_DOCUMENTATION.md for API details
   - Review DATABASE_SCHEMA.md for data models

2. ✅ **Customize the System**
   - Update branding and colors
   - Configure payment gateways
   - Set up email service
   - Configure cloud storage (AWS S3)

3. ✅ **Add Sample Data**
   - Import product catalog
   - Create employee accounts
   - Add suppliers
   - Set up customer database

4. ✅ **Train AI Models**
   - Collect historical sales data
   - Train demand forecasting model
   - Train price optimization model
   - Configure chatbot

5. ✅ **Deploy to Production**
   - Follow DEPLOYMENT_GUIDE.md
   - Set up monitoring
   - Configure backups
   - Perform security audit

---

## Getting Help

- 📖 **Documentation**: Check the `/docs` folder
- 🐛 **Issues**: Submit on GitHub Issues
- 💬 **Community**: Join our Discord server
- 📧 **Email**: support@yourstore.com

---

## What's Included

✅ Complete backend API with authentication
✅ Modern React frontend with responsive design
✅ AI-powered demand forecasting
✅ Dynamic price optimization
✅ Real-time inventory tracking
✅ POS system with barcode scanning
✅ Comprehensive reporting
✅ Employee performance tracking
✅ Customer management
✅ Multi-role access control
✅ Payment gateway integration
✅ Email notifications
✅ Data export (PDF/Excel)
✅ Mobile responsive design
✅ API documentation
✅ Docker support
✅ Automated testing

---

**Happy Coding! 🎉**

If you encounter any issues, please check the troubleshooting section or reach out for support.
