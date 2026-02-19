# Deployment Guide - Dress Store Inventory Management System

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Environment Setup](#environment-setup)
3. [Backend Setup](#backend-setup)
4. [Frontend Setup](#frontend-setup)
5. [AI Services Setup](#ai-services-setup)
6. [Database Configuration](#database-configuration)
7. [Deployment Options](#deployment-options)
8. [Testing](#testing)
9. [Maintenance](#maintenance)

---

## Prerequisites

### Required Software
- **Node.js**: v18.x or higher
- **Python**: 3.10 or higher
- **MongoDB**: 6.x or higher
- **Redis**: 6.x or higher
- **Git**: Latest version
- **Docker** (optional but recommended): Latest version

### Development Tools
- VS Code or preferred IDE
- Postman or similar API testing tool
- MongoDB Compass (optional)

---

## Environment Setup

### 1. Clone Repository
```bash
git clone https://github.com/yourusername/dress-store-inventory.git
cd dress-store-inventory
```

### 2. Create Environment Files

#### Backend (.env)
Create `/server/.env`:
```env
# Server Configuration
NODE_ENV=development
PORT=5000
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:3001

# Database
MONGODB_URI=mongodb://localhost:27017/dress_store_inventory
REDIS_URL=redis://localhost:6379

# JWT Configuration
JWT_SECRET=your_super_secret_jwt_key_change_this_in_production
JWT_EXPIRE=1h
JWT_REFRESH_SECRET=your_refresh_token_secret_change_this
JWT_REFRESH_EXPIRE=7d

# AWS S3 Configuration
AWS_ACCESS_KEY_ID=your_aws_access_key
AWS_SECRET_ACCESS_KEY=your_aws_secret_key
AWS_REGION=us-east-1
AWS_S3_BUCKET=dress-store-images

# Payment Gateway
STRIPE_SECRET_KEY=sk_test_your_stripe_key
STRIPE_WEBHOOK_SECRET=whsec_your_webhook_secret
PAYPAL_CLIENT_ID=your_paypal_client_id
PAYPAL_CLIENT_SECRET=your_paypal_secret

# Email Service (SendGrid, Mailgun, etc.)
EMAIL_SERVICE=sendgrid
EMAIL_API_KEY=your_email_api_key
EMAIL_FROM=noreply@yourstore.com

# AI Service
AI_SERVICE_URL=http://localhost:8000

# Logging
LOG_LEVEL=info
LOG_FILE=logs/app.log
```

#### Frontend (.env)
Create `/client/.env`:
```env
REACT_APP_API_URL=http://localhost:5000/api/v1
REACT_APP_STRIPE_PUBLIC_KEY=pk_test_your_stripe_public_key
REACT_APP_GOOGLE_MAPS_API_KEY=your_google_maps_key
```

#### AI Services (.env)
Create `/ai-services/.env`:
```env
MONGODB_URI=mongodb://localhost:27017/dress_store_inventory
MODEL_PATH=/models
LOG_LEVEL=INFO
```

---

## Backend Setup

### 1. Install Dependencies
```bash
cd server
npm install
```

### 2. Required Packages
The main dependencies are:
```json
{
  "dependencies": {
    "express": "^4.18.2",
    "mongoose": "^8.0.0",
    "redis": "^4.6.0",
    "jsonwebtoken": "^9.0.2",
    "bcryptjs": "^2.4.3",
    "dotenv": "^16.3.1",
    "cors": "^2.8.5",
    "helmet": "^7.1.0",
    "morgan": "^1.10.0",
    "express-rate-limit": "^7.1.0",
    "compression": "^1.7.4",
    "express-mongo-sanitize": "^2.2.0",
    "multer": "^1.4.5-lts.1",
    "aws-sdk": "^2.1490.0",
    "stripe": "^14.0.0",
    "winston": "^3.11.0",
    "joi": "^17.11.0",
    "pdfkit": "^0.13.0",
    "nodemailer": "^6.9.7"
  },
  "devDependencies": {
    "nodemon": "^3.0.1",
    "jest": "^29.7.0",
    "supertest": "^6.3.3",
    "@types/node": "^20.10.0"
  }
}
```

### 3. Database Initialization
```bash
# Start MongoDB
mongod --dbpath /path/to/data/db

# Start Redis
redis-server

# Run database seeder (optional)
npm run seed
```

### 4. Start Backend Server
```bash
# Development mode
npm run dev

# Production mode
npm start
```

The server will run on `http://localhost:5000`

---

## Frontend Setup

### 1. Install Dependencies
```bash
cd client
npm install
```

### 2. Required Packages
```json
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.20.0",
    "redux": "^5.0.0",
    "@reduxjs/toolkit": "^2.0.0",
    "react-redux": "^9.0.0",
    "axios": "^1.6.0",
    "@tanstack/react-query": "^5.10.0",
    "chart.js": "^4.4.0",
    "react-chartjs-2": "^5.2.0",
    "lucide-react": "^0.292.0",
    "tailwindcss": "^3.3.0",
    "zod": "^3.22.4",
    "react-hook-form": "^7.48.2",
    "date-fns": "^2.30.0",
    "react-hot-toast": "^2.4.1"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.2.0",
    "vite": "^5.0.0",
    "autoprefixer": "^10.4.16",
    "postcss": "^8.4.32"
  }
}
```

### 3. Build Configuration
```bash
# Development mode
npm run dev

# Production build
npm run build

# Preview production build
npm run preview
```

The application will run on `http://localhost:3000`

---

## AI Services Setup

### 1. Create Virtual Environment
```bash
cd ai-services
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On macOS/Linux:
source venv/bin/activate
```

### 2. Install Dependencies
```bash
pip install -r requirements.txt
```

**requirements.txt:**
```txt
fastapi==0.104.1
uvicorn[standard]==0.24.0
tensorflow==2.15.0
scikit-learn==1.3.2
pandas==2.1.3
numpy==1.26.2
prophet==1.1.5
opencv-python==4.8.1
python-multipart==0.0.6
pydantic==2.5.0
python-dotenv==1.0.0
pymongo==4.6.0
redis==5.0.1
```

### 3. Start AI Services
```bash
uvicorn api.main:app --host 0.0.0.0 --port 8000 --reload
```

The AI services will run on `http://localhost:8000`

---

## Database Configuration

### MongoDB Setup

#### 1. Create Database and Collections
```javascript
// Connect to MongoDB
use dress_store_inventory

// Create collections with validators
db.createCollection("products", {
  validator: {
    $jsonSchema: {
      required: ["name", "productCode", "category", "basePrice"],
      properties: {
        name: { type: "string" },
        productCode: { type: "string" },
        category: { type: "string" },
        basePrice: { type: "number", minimum: 0 }
      }
    }
  }
})
```

#### 2. Create Indexes
```javascript
// Products indexes
db.products.createIndex({ "productCode": 1 }, { unique: true })
db.products.createIndex({ "variations.sku": 1 })
db.products.createIndex({ "variations.barcode": 1 }, { unique: true })
db.products.createIndex({ "name": "text", "description": "text" })

// Sales indexes
db.sales.createIndex({ "invoiceNumber": 1 }, { unique: true })
db.sales.createIndex({ "createdAt": -1 })
db.sales.createIndex({ "employee.id": 1 })

// Inventory indexes
db.inventory.createIndex({ "sku": 1 }, { unique: true })
db.inventory.createIndex({ "stock.quantity": 1 })

// Employees indexes
db.employees.createIndex({ "employeeId": 1 }, { unique: true })
db.employees.createIndex({ "personal.email": 1 }, { unique: true })
```

#### 3. Seed Initial Data (Optional)
```bash
cd server
npm run seed
```

### Redis Configuration

#### 1. Redis Configuration File (redis.conf)
```conf
# Network
bind 127.0.0.1
port 6379

# Memory
maxmemory 256mb
maxmemory-policy allkeys-lru

# Persistence
save 900 1
save 300 10
save 60 10000

# Security (uncomment in production)
# requirepass your_strong_password
```

#### 2. Start Redis
```bash
redis-server /path/to/redis.conf
```

---

## Deployment Options

### Option 1: Traditional Deployment

#### Backend Deployment (PM2)
```bash
# Install PM2 globally
npm install -g pm2

# Start application
cd server
pm2 start server.js --name dress-store-api

# Set up auto-restart on system reboot
pm2 startup
pm2 save

# Monitor
pm2 status
pm2 logs dress-store-api
```

#### Frontend Deployment (Nginx)
```bash
# Build production assets
cd client
npm run build

# Copy to nginx directory
sudo cp -r dist/* /var/www/dress-store-frontend/

# Nginx configuration
```

**nginx.conf:**
```nginx
server {
    listen 80;
    server_name your-domain.com;

    root /var/www/dress-store-frontend;
    index index.html;

    # Frontend
    location / {
        try_files $uri $uri/ /index.html;
    }

    # API Proxy
    location /api {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml;
}
```

### Option 2: Docker Deployment

#### 1. Create Dockerfiles

**Backend Dockerfile** (`server/Dockerfile`):
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .

EXPOSE 5000

CMD ["node", "server.js"]
```

**Frontend Dockerfile** (`client/Dockerfile`):
```dockerfile
FROM node:18-alpine as build

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM nginx:alpine

COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

**AI Services Dockerfile** (`ai-services/Dockerfile`):
```dockerfile
FROM python:3.10-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD ["uvicorn", "api.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

#### 2. Docker Compose

**docker-compose.yml:**
```yaml
version: '3.8'

services:
  mongodb:
    image: mongo:6
    container_name: dress_store_mongodb
    restart: always
    ports:
      - "27017:27017"
    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: password123
      MONGO_INITDB_DATABASE: dress_store_inventory
    volumes:
      - mongodb_data:/data/db

  redis:
    image: redis:7-alpine
    container_name: dress_store_redis
    restart: always
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data

  backend:
    build:
      context: ./server
      dockerfile: Dockerfile
    container_name: dress_store_backend
    restart: always
    ports:
      - "5000:5000"
    environment:
      NODE_ENV: production
      MONGODB_URI: mongodb://admin:password123@mongodb:27017/dress_store_inventory?authSource=admin
      REDIS_URL: redis://redis:6379
    depends_on:
      - mongodb
      - redis
    volumes:
      - ./server/logs:/app/logs

  ai-services:
    build:
      context: ./ai-services
      dockerfile: Dockerfile
    container_name: dress_store_ai
    restart: always
    ports:
      - "8000:8000"
    environment:
      MONGODB_URI: mongodb://admin:password123@mongodb:27017/dress_store_inventory?authSource=admin
    depends_on:
      - mongodb
    volumes:
      - ./ai-services/models:/app/models

  frontend:
    build:
      context: ./client
      dockerfile: Dockerfile
    container_name: dress_store_frontend
    restart: always
    ports:
      - "80:80"
    depends_on:
      - backend

volumes:
  mongodb_data:
  redis_data:
```

#### 3. Deploy with Docker Compose
```bash
# Build and start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down

# Rebuild services
docker-compose up -d --build
```

---

## Testing

### Backend Testing
```bash
cd server

# Run all tests
npm test

# Run with coverage
npm run test:coverage

# Run specific test file
npm test -- auth.test.js
```

### Frontend Testing
```bash
cd client

# Run all tests
npm test

# Run with coverage
npm run test:coverage

# E2E tests
npm run test:e2e
```

### API Testing with Postman
Import the Postman collection from `/docs/postman_collection.json`

---

## Maintenance

### Daily Tasks
- Monitor application logs
- Check system resources (CPU, memory, disk)
- Review error reports
- Monitor database performance

### Weekly Tasks
- Review backup status
- Analyze performance metrics
- Update dependencies (if needed)
- Review security alerts

### Monthly Tasks
- Full system backup
- Database optimization and cleanup
- Performance audit
- Security audit
- Update documentation

### Backup Strategy
```bash
# MongoDB backup
mongodump --uri="mongodb://localhost:27017/dress_store_inventory" --out=/backups/$(date +%Y%m%d)

# Automated backup script
#!/bin/bash
BACKUP_DIR="/backups"
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p $BACKUP_DIR

# MongoDB backup
mongodump --uri="mongodb://localhost:27017/dress_store_inventory" --out=$BACKUP_DIR/$DATE

# Compress
tar -czf $BACKUP_DIR/backup_$DATE.tar.gz $BACKUP_DIR/$DATE
rm -rf $BACKUP_DIR/$DATE

# Keep only last 30 days of backups
find $BACKUP_DIR -name "backup_*.tar.gz" -mtime +30 -delete
```

### Monitoring Setup
```bash
# Install monitoring tools
npm install -g pm2
pm2 install pm2-logrotate

# Configure log rotation
pm2 set pm2-logrotate:max_size 10M
pm2 set pm2-logrotate:retain 30
```

---

## Troubleshooting

### Common Issues

**MongoDB Connection Failed**
```bash
# Check if MongoDB is running
sudo systemctl status mongodb

# Check connection string
# Ensure correct host, port, and credentials
```

**Redis Connection Failed**
```bash
# Check if Redis is running
redis-cli ping

# Should return PONG
```

**Frontend Cannot Connect to Backend**
```bash
# Check CORS settings in backend
# Verify API URL in frontend .env
# Check network/firewall rules
```

**AI Services Not Responding**
```bash
# Check if service is running
curl http://localhost:8000/health

# Check logs
docker logs dress_store_ai
```

---

## Production Checklist

- [ ] All environment variables set properly
- [ ] Database indexes created
- [ ] SSL/TLS certificates configured
- [ ] Firewall rules configured
- [ ] Backup system in place
- [ ] Monitoring and logging configured
- [ ] Error tracking (Sentry) configured
- [ ] Rate limiting enabled
- [ ] Security headers configured
- [ ] CORS properly configured
- [ ] API documentation accessible
- [ ] User authentication tested
- [ ] Payment gateway tested
- [ ] Email service tested
- [ ] Load testing completed
- [ ] Disaster recovery plan documented

---

## Support and Documentation

- **API Documentation**: http://localhost:5000/api-docs
- **User Guide**: `/docs/user-guide.pdf`
- **Admin Guide**: `/docs/admin-guide.pdf`
- **Support Email**: support@yourstore.com

---

**Last Updated**: February 2024
**Version**: 1.0.0
