# API Documentation

Base URL: `http://localhost:5000/api/v1`

## Table of Contents
1. [Authentication](#authentication)
2. [Products](#products)
3. [Inventory](#inventory)
4. [Sales](#sales)
5. [Returns](#returns)
6. [Employees](#employees)
7. [Customers](#customers)
8. [Reports](#reports)
9. [AI Services](#ai-services)
10. [Notifications](#notifications)

---

## Authentication

### POST /auth/register
Register a new employee account (Admin only)

**Request:**
```json
{
  "employeeId": "EMP-001",
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe@store.com",
  "password": "SecurePass123!",
  "role": "sales",
  "position": "Sales Associate",
  "department": "Retail",
  "hireDate": "2024-01-15"
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "message": "Employee registered successfully",
  "data": {
    "employeeId": "EMP-001",
    "firstName": "John",
    "lastName": "Doe",
    "email": "john.doe@store.com",
    "role": "sales"
  }
}
```

### POST /auth/login
Login to the system

**Request:**
```json
{
  "email": "john.doe@store.com",
  "password": "SecurePass123!"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": "507f1f77bcf86cd799439011",
      "employeeId": "EMP-001",
      "firstName": "John",
      "lastName": "Doe",
      "email": "john.doe@store.com",
      "role": "sales",
      "permissions": ["products:read", "sales:create", "sales:read"]
    }
  }
}
```

### POST /auth/refresh
Refresh access token

**Request:**
```json
{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### POST /auth/logout
Logout current session

**Headers:**
```
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

---

## Products

### GET /products
Get all products with pagination and filters

**Query Parameters:**
- `page` (default: 1)
- `limit` (default: 20)
- `category` (optional)
- `status` (optional: active, discontinued, out_of_stock)
- `search` (optional: searches name, description, tags)
- `sortBy` (optional: createdAt, name, price)
- `sortOrder` (optional: asc, desc)

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "products": [
      {
        "_id": "507f1f77bcf86cd799439011",
        "name": "Summer Floral Dress",
        "productCode": "DRS-2024-001",
        "description": "Beautiful summer dress with floral pattern",
        "category": "Casual",
        "brand": "Fashion Co",
        "basePrice": 79.99,
        "images": [
          {
            "url": "https://s3.amazonaws.com/...",
            "isPrimary": true
          }
        ],
        "variations": [
          {
            "sku": "DRS-2024-001-RED-38",
            "barcode": "1234567890123",
            "color": "Red",
            "size": "38",
            "price": 79.99,
            "stock": 15
          }
        ],
        "status": "active",
        "createdAt": "2024-01-15T10:30:00Z"
      }
    ],
    "pagination": {
      "currentPage": 1,
      "totalPages": 5,
      "totalProducts": 98,
      "limit": 20
    }
  }
}
```

### GET /products/:id
Get a single product by ID

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "_id": "507f1f77bcf86cd799439011",
    "name": "Summer Floral Dress",
    "productCode": "DRS-2024-001",
    "variations": [...],
    "supplier": {
      "name": "Textile Imports Ltd",
      "contactPerson": "Jane Smith",
      "email": "jane@textiles.com"
    }
  }
}
```

### POST /products
Create a new product (Admin, Manager, Inventory Manager)

**Request:**
```json
{
  "name": "Summer Floral Dress",
  "productCode": "DRS-2024-001",
  "description": "Beautiful summer dress",
  "category": "Casual",
  "brand": "Fashion Co",
  "basePrice": 79.99,
  "costPrice": 45.00,
  "supplier": {
    "name": "Textile Imports Ltd",
    "contactPerson": "Jane Smith",
    "email": "jane@textiles.com",
    "phone": "+1-555-0123"
  },
  "variations": [
    {
      "color": "Red",
      "size": "38",
      "price": 79.99,
      "stock": 15,
      "lowStockThreshold": 5
    },
    {
      "color": "Blue",
      "size": "40",
      "price": 79.99,
      "stock": 20,
      "lowStockThreshold": 5
    }
  ],
  "tags": ["summer", "floral", "casual"]
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "message": "Product created successfully",
  "data": {
    "_id": "507f1f77bcf86cd799439011",
    "name": "Summer Floral Dress",
    "productCode": "DRS-2024-001",
    "variations": [
      {
        "sku": "DRS-2024-001-RED-38",
        "barcode": "1234567890123",
        "color": "Red",
        "size": "38",
        "price": 79.99,
        "stock": 15
      }
    ]
  }
}
```

### PUT /products/:id
Update a product (Admin, Manager, Inventory Manager)

**Request:**
```json
{
  "name": "Summer Floral Dress - Updated",
  "basePrice": 84.99,
  "status": "active"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Product updated successfully",
  "data": { ... }
}
```

### DELETE /products/:id
Delete a product (Admin only)

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Product deleted successfully"
}
```

### POST /products/:id/variations
Add a new variation to existing product

**Request:**
```json
{
  "color": "Green",
  "size": "42",
  "price": 79.99,
  "stock": 10,
  "lowStockThreshold": 5
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "message": "Variation added successfully",
  "data": {
    "sku": "DRS-2024-001-GREEN-42",
    "barcode": "1234567890456",
    "color": "Green",
    "size": "42",
    "price": 79.99,
    "stock": 10
  }
}
```

### POST /products/:id/images
Upload product images

**Request:** `multipart/form-data`
```
images: [File, File, ...]
isPrimary: 0 (index of primary image)
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Images uploaded successfully",
  "data": {
    "images": [
      {
        "url": "https://s3.amazonaws.com/bucket/product1.jpg",
        "isPrimary": true
      }
    ]
  }
}
```

---

## Inventory

### GET /inventory
Get inventory levels with filters

**Query Parameters:**
- `lowStock` (boolean: true/false)
- `sku` (optional)
- `location` (optional)
- `page`, `limit`

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "inventory": [
      {
        "_id": "507f1f77bcf86cd799439012",
        "productId": "507f1f77bcf86cd799439011",
        "sku": "DRS-2024-001-RED-38",
        "barcode": "1234567890123",
        "location": "Main Store",
        "stock": {
          "quantity": 15,
          "reserved": 2,
          "available": 13
        },
        "reorderPoint": 5,
        "aiRecommendations": {
          "suggestedReorderQuantity": 20,
          "estimatedRunoutDate": "2024-02-28",
          "demandTrend": "increasing"
        },
        "lastRestocked": "2024-01-15T10:30:00Z",
        "lastSold": "2024-02-10T14:20:00Z"
      }
    ]
  }
}
```

### GET /inventory/low-stock
Get items below reorder point

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "lowStockItems": [
      {
        "sku": "DRS-2024-001-RED-38",
        "productName": "Summer Floral Dress",
        "color": "Red",
        "size": "38",
        "currentStock": 3,
        "reorderPoint": 5,
        "suggestedReorderQuantity": 20
      }
    ],
    "totalItems": 12
  }
}
```

### POST /inventory/adjust
Manually adjust inventory (Admin, Inventory Manager)

**Request:**
```json
{
  "sku": "DRS-2024-001-RED-38",
  "adjustment": -2,
  "reason": "Damaged items removed",
  "notes": "Water damage during storage"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Inventory adjusted successfully",
  "data": {
    "sku": "DRS-2024-001-RED-38",
    "previousQuantity": 15,
    "newQuantity": 13,
    "adjustment": -2
  }
}
```

### POST /inventory/transfer
Transfer stock between locations

**Request:**
```json
{
  "sku": "DRS-2024-001-RED-38",
  "fromLocation": "Warehouse A",
  "toLocation": "Main Store",
  "quantity": 10
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Stock transferred successfully"
}
```

### GET /inventory/:sku/movements
Get stock movement history for a SKU

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "movements": [
      {
        "type": "sale",
        "quantity": -1,
        "reference": "INV-2024-00123",
        "performedBy": "John Doe",
        "timestamp": "2024-02-10T14:20:00Z"
      },
      {
        "type": "purchase",
        "quantity": 20,
        "reference": "PO-2024-00005",
        "performedBy": "System",
        "timestamp": "2024-01-15T10:30:00Z"
      }
    ]
  }
}
```

---

## Sales

### POST /sales/scan-item
Scan an item for POS (add to cart)

**Request:**
```json
{
  "barcode": "1234567890123",
  "quantity": 1
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "item": {
      "sku": "DRS-2024-001-RED-38",
      "name": "Summer Floral Dress",
      "color": "Red",
      "size": "38",
      "price": 79.99,
      "quantity": 1,
      "subtotal": 79.99,
      "inStock": true,
      "availableQuantity": 15
    },
    "cart": {
      "items": [...],
      "subtotal": 79.99,
      "tax": 6.40,
      "total": 86.39
    }
  }
}
```

### GET /sales/cart
Get current cart

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "sku": "DRS-2024-001-RED-38",
        "name": "Summer Floral Dress",
        "color": "Red",
        "size": "38",
        "price": 79.99,
        "quantity": 1,
        "subtotal": 79.99
      }
    ],
    "subtotal": 79.99,
    "tax": 6.40,
    "discount": 0,
    "total": 86.39
  }
}
```

### POST /sales/checkout
Complete a sale

**Request:**
```json
{
  "customer": {
    "name": "Jane Customer",
    "email": "jane@example.com",
    "phone": "+1-555-0199"
  },
  "payment": {
    "method": "card",
    "provider": "stripe",
    "transactionId": "ch_3NHT..."
  },
  "discount": 0,
  "amountPaid": 86.39
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "message": "Sale completed successfully",
  "data": {
    "_id": "507f1f77bcf86cd799439013",
    "invoiceNumber": "INV-2024-00123",
    "items": [...],
    "financial": {
      "subtotal": 79.99,
      "taxAmount": 6.40,
      "total": 86.39
    },
    "payment": {
      "method": "card",
      "status": "completed"
    },
    "createdAt": "2024-02-10T14:20:00Z",
    "invoiceUrl": "https://s3.amazonaws.com/invoices/INV-2024-00123.pdf"
  }
}
```

### GET /sales
Get all sales with filters

**Query Parameters:**
- `startDate`, `endDate`
- `employeeId`
- `status`
- `page`, `limit`

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "sales": [...],
    "summary": {
      "totalSales": 156,
      "totalRevenue": 12458.67,
      "averageOrderValue": 79.86
    },
    "pagination": { ... }
  }
}
```

### GET /sales/:id
Get sale details

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "_id": "507f1f77bcf86cd799439013",
    "invoiceNumber": "INV-2024-00123",
    "items": [...],
    "customer": {...},
    "employee": {...},
    "financial": {...},
    "payment": {...}
  }
}
```

### POST /sales/:id/cancel
Cancel a sale (Admin, Manager)

**Request:**
```json
{
  "reason": "Customer request",
  "restockItems": true
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Sale cancelled successfully"
}
```

---

## Returns

### POST /returns
Process a return

**Request:**
```json
{
  "originalSaleId": "507f1f77bcf86cd799439013",
  "items": [
    {
      "sku": "DRS-2024-001-RED-38",
      "quantity": 1,
      "reason": "wrong_size",
      "condition": "new",
      "restockable": true
    }
  ],
  "refundMethod": "original_payment",
  "isExchange": false
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "message": "Return processed successfully",
  "data": {
    "_id": "507f1f77bcf86cd799439014",
    "returnNumber": "RET-2024-00045",
    "originalSaleId": "507f1f77bcf86cd799439013",
    "items": [...],
    "refund": {
      "totalAmount": 86.39,
      "method": "original_payment",
      "status": "pending"
    }
  }
}
```

### POST /returns/:id/approve
Approve a return (Admin, Manager)

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Return approved and refund processed"
}
```

### GET /returns
Get all returns

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "returns": [...],
    "pagination": { ... }
  }
}
```

---

## Employees

### GET /employees
Get all employees

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "employees": [
      {
        "_id": "507f1f77bcf86cd799439011",
        "employeeId": "EMP-001",
        "personal": {
          "firstName": "John",
          "lastName": "Doe",
          "email": "john.doe@store.com"
        },
        "employment": {
          "position": "Sales Associate",
          "status": "active"
        },
        "auth": {
          "role": "sales"
        },
        "performance": {
          "totalSales": 234,
          "totalRevenue": 18567.89
        }
      }
    ]
  }
}
```

### GET /employees/:id/performance
Get employee performance metrics

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "employee": {
      "name": "John Doe",
      "position": "Sales Associate"
    },
    "metrics": {
      "totalSales": 234,
      "totalRevenue": 18567.89,
      "averageTransactionValue": 79.35,
      "salesThisMonth": 45,
      "revenueThisMonth": 3567.89,
      "topSellingProducts": [...],
      "customerSatisfactionScore": 4.7
    },
    "comparison": {
      "vsLastMonth": "+12%",
      "vsTeamAverage": "+8%"
    }
  }
}
```

### PUT /employees/:id
Update employee information

**Request:**
```json
{
  "employment": {
    "position": "Senior Sales Associate",
    "salary": 45000
  }
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Employee updated successfully"
}
```

---

## Customers

### POST /customers
Create a new customer

**Request:**
```json
{
  "firstName": "Jane",
  "lastName": "Customer",
  "email": "jane@example.com",
  "phone": "+1-555-0199",
  "address": {
    "street": "123 Main St",
    "city": "New York",
    "state": "NY",
    "zipCode": "10001"
  }
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "data": {
    "customerId": "CUST-00001",
    "firstName": "Jane",
    "lastName": "Customer"
  }
}
```

### GET /customers/:id
Get customer details

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "customerId": "CUST-00001",
    "personal": {...},
    "loyalty": {
      "points": 450,
      "tier": "silver"
    },
    "purchaseHistory": {
      "totalOrders": 12,
      "totalSpent": 1245.67,
      "lastPurchaseDate": "2024-02-10"
    },
    "aiInsights": {
      "customerSegment": "frequent",
      "recommendedProducts": [...]
    }
  }
}
```

### GET /customers/search
Search customers

**Query Parameters:**
- `query` (search email, phone, name)

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "customers": [...]
  }
}
```

---

## Reports

### GET /reports/sales
Generate sales report

**Query Parameters:**
- `startDate`, `endDate`
- `groupBy` (day, week, month)
- `employeeId` (optional)

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "period": {
      "start": "2024-02-01",
      "end": "2024-02-29"
    },
    "summary": {
      "totalSales": 456,
      "totalRevenue": 36789.45,
      "averageOrderValue": 80.63,
      "totalProfit": 18394.73,
      "profitMargin": 50.02
    },
    "breakdown": [
      {
        "date": "2024-02-01",
        "sales": 15,
        "revenue": 1234.56
      }
    ],
    "topProducts": [...],
    "topEmployees": [...]
  }
}
```

### GET /reports/inventory
Generate inventory report

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "totalProducts": 245,
    "totalVariations": 1234,
    "totalStockValue": 156789.45,
    "lowStockItems": 23,
    "outOfStockItems": 5,
    "categoryBreakdown": [...],
    "slowMovingItems": [...]
  }
}
```

### GET /reports/employees
Generate employee performance report

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "employees": [
      {
        "name": "John Doe",
        "totalSales": 234,
        "revenue": 18567.89,
        "averageOrderValue": 79.35
      }
    ],
    "topPerformers": [...],
    "summary": {...}
  }
}
```

### POST /reports/export
Export report to PDF/Excel

**Request:**
```json
{
  "reportType": "sales",
  "format": "pdf",
  "startDate": "2024-02-01",
  "endDate": "2024-02-29"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "downloadUrl": "https://s3.amazonaws.com/reports/sales-report-202402.pdf",
    "expiresAt": "2024-02-15T10:30:00Z"
  }
}
```

---

## AI Services

### POST /ai/demand-forecast
Get demand forecast for products

**Request:**
```json
{
  "sku": "DRS-2024-001-RED-38",
  "forecastPeriod": 30
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "sku": "DRS-2024-001-RED-38",
    "forecast": [
      {
        "date": "2024-02-15",
        "predictedDemand": 5,
        "confidenceInterval": {
          "lower": 3,
          "upper": 7
        }
      }
    ],
    "recommendedReorder": {
      "quantity": 50,
      "estimatedRunoutDate": "2024-02-28"
    },
    "trend": "increasing"
  }
}
```

### POST /ai/price-optimize
Get price optimization recommendation

**Request:**
```json
{
  "sku": "DRS-2024-001-RED-38"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "currentPrice": 79.99,
    "recommendedPrice": 84.99,
    "reasoning": "High demand, low stock, competitor pricing higher",
    "expectedDemandChange": -2.5,
    "expectedRevenueChange": +5.8
  }
}
```

### POST /ai/image-recognize
Classify product from image

**Request:** `multipart/form-data`
```
image: File
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "predictions": [
      {
        "category": "Casual Dress",
        "confidence": 0.95
      },
      {
        "attributes": {
          "pattern": "Floral",
          "sleeve": "Short",
          "length": "Midi"
        }
      }
    ],
    "suggestedTags": ["summer", "floral", "casual"]
  }
}
```

### POST /ai/chatbot
AI assistant for inventory queries

**Request:**
```json
{
  "query": "Do we have any red dresses in size 38?",
  "context": {
    "employeeId": "EMP-001"
  }
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "response": "Yes, we have 3 red dresses available in size 38: Summer Floral Dress (15 in stock), Evening Gown (8 in stock), and Cocktail Dress (2 in stock).",
    "relatedProducts": [...],
    "actions": [
      {
        "type": "view_product",
        "productId": "507f1f77bcf86cd799439011"
      }
    ]
  }
}
```

---

## Notifications

### GET /notifications
Get user notifications

**Query Parameters:**
- `read` (boolean)
- `type`
- `priority`

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "notifications": [
      {
        "_id": "507f1f77bcf86cd799439015",
        "type": "low_stock",
        "priority": "high",
        "title": "Low Stock Alert",
        "message": "Summer Floral Dress (Red, Size 38) is running low. Current stock: 3",
        "read": false,
        "createdAt": "2024-02-10T14:20:00Z",
        "actions": [
          {
            "label": "Create Purchase Order",
            "type": "custom",
            "url": "/purchase-orders/create?sku=DRS-2024-001-RED-38"
          }
        ]
      }
    ],
    "unreadCount": 5
  }
}
```

### PUT /notifications/:id/read
Mark notification as read

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Notification marked as read"
}
```

---

## Error Responses

All endpoints may return the following error formats:

### 400 Bad Request
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid request data",
    "details": [
      {
        "field": "email",
        "message": "Email is required"
      }
    ]
  }
}
```

### 401 Unauthorized
```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Invalid or expired token"
  }
}
```

### 403 Forbidden
```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You don't have permission to perform this action"
  }
}
```

### 404 Not Found
```json
{
  "success": false,
  "error": {
    "code": "NOT_FOUND",
    "message": "Resource not found"
  }
}
```

### 500 Internal Server Error
```json
{
  "success": false,
  "error": {
    "code": "INTERNAL_ERROR",
    "message": "An unexpected error occurred"
  }
}
```

---

## Rate Limiting

- **General endpoints**: 100 requests per minute
- **Auth endpoints**: 10 requests per minute
- **AI endpoints**: 20 requests per minute

Rate limit headers:
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1644508800
```

---

**Next Steps**: Frontend implementation code and AI service implementation.
