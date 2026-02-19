# Database Schema Design

## MongoDB Collections

### 1. Products Collection

```javascript
{
  _id: ObjectId("..."),
  name: String,                    // "Summer Floral Dress"
  productCode: String,             // "DRS-2024-001" (unique)
  description: String,
  category: String,                // "Casual", "Formal", "Party"
  brand: String,
  supplier: {
    id: ObjectId("..."),
    name: String,
    contactPerson: String,
    email: String,
    phone: String
  },
  basePrice: Number,               // Base price before variations
  costPrice: Number,               // Purchase cost
  images: [
    {
      url: String,                 // S3 URL
      isPrimary: Boolean,
      altText: String
    }
  ],
  variations: [
    {
      sku: String,                 // "DRS-2024-001-RED-38" (unique)
      barcode: String,             // "1234567890123" (EAN-13)
      color: String,               // "Red"
      size: String,                // "38"
      price: Number,               // Can vary by variation
      stock: Number,               // Current quantity
      lowStockThreshold: Number,   // Alert when stock <= this
      images: [String]             // Specific variation images
    }
  ],
  tags: [String],                  // ["summer", "floral", "casual"]
  status: String,                  // "active", "discontinued", "out_of_stock"
  createdBy: ObjectId("..."),      // Employee who added it
  createdAt: Date,
  updatedAt: Date
}
```

**Indexes:**
```javascript
db.products.createIndex({ "productCode": 1 }, { unique: true })
db.products.createIndex({ "variations.sku": 1 })
db.products.createIndex({ "variations.barcode": 1 }, { unique: true, sparse: true })
db.products.createIndex({ "name": "text", "description": "text", "tags": "text" })
db.products.createIndex({ "category": 1, "status": 1 })
```

### 2. Inventory Collection

```javascript
{
  _id: ObjectId("..."),
  productId: ObjectId("..."),
  sku: String,                     // References product variation
  barcode: String,
  location: String,                // "Main Store", "Warehouse A"
  
  stock: {
    quantity: Number,              // Current available quantity
    reserved: Number,              // Reserved for pending orders
    available: Number              // quantity - reserved
  },
  
  movements: [
    {
      type: String,                // "sale", "purchase", "return", "adjustment", "transfer"
      quantity: Number,            // +/- number
      reference: String,           // Related document ID (sale ID, PO number)
      reason: String,              // For adjustments
      performedBy: ObjectId("..."), // Employee ID
      timestamp: Date
    }
  ],
  
  reorderPoint: Number,            // When to reorder
  reorderQuantity: Number,         // How much to reorder
  maxStock: Number,                // Maximum stock level
  
  lastRestocked: Date,
  lastSold: Date,
  
  aiRecommendations: {
    suggestedReorderQuantity: Number,
    estimatedRunoutDate: Date,
    demandTrend: String,           // "increasing", "stable", "decreasing"
    lastUpdated: Date
  },
  
  updatedAt: Date
}
```

**Indexes:**
```javascript
db.inventory.createIndex({ "sku": 1 }, { unique: true })
db.inventory.createIndex({ "barcode": 1 })
db.inventory.createIndex({ "productId": 1 })
db.inventory.createIndex({ "stock.quantity": 1 })
```

### 3. Sales Collection

```javascript
{
  _id: ObjectId("..."),
  invoiceNumber: String,           // "INV-2024-00001" (auto-generated, unique)
  
  items: [
    {
      productId: ObjectId("..."),
      sku: String,
      barcode: String,
      name: String,
      color: String,
      size: String,
      quantity: Number,
      unitPrice: Number,           // Price at time of sale
      discount: Number,            // Percentage or fixed amount
      subtotal: Number,            // (unitPrice * quantity) - discount
      tax: Number
    }
  ],
  
  customer: {
    id: ObjectId("..."),           // Optional, can be null for walk-in
    name: String,
    email: String,
    phone: String,
    loyaltyPoints: Number
  },
  
  financial: {
    subtotal: Number,              // Sum of all item subtotals
    taxAmount: Number,
    discount: Number,              // Overall discount
    total: Number,                 // Final amount
    amountPaid: Number,
    change: Number
  },
  
  payment: {
    method: String,                // "cash", "card", "digital_wallet", "split"
    status: String,                // "completed", "pending", "failed", "refunded"
    transactionId: String,         // From payment gateway
    cardLast4: String,             // For card payments
    provider: String               // "stripe", "paypal", "cash"
  },
  
  employee: {
    id: ObjectId("..."),
    name: String,
    role: String
  },
  
  status: String,                  // "completed", "cancelled", "returned"
  location: String,                // Store location
  
  notes: String,
  returnedItems: [ObjectId("...")], // References to return documents
  
  createdAt: Date,
  completedAt: Date,
  updatedAt: Date
}
```

**Indexes:**
```javascript
db.sales.createIndex({ "invoiceNumber": 1 }, { unique: true })
db.sales.createIndex({ "createdAt": -1 })
db.sales.createIndex({ "employee.id": 1, "createdAt": -1 })
db.sales.createIndex({ "status": 1, "createdAt": -1 })
db.sales.createIndex({ "items.sku": 1 })
```

### 4. Returns Collection

```javascript
{
  _id: ObjectId("..."),
  returnNumber: String,            // "RET-2024-00001" (unique)
  originalSaleId: ObjectId("..."),
  invoiceNumber: String,
  
  items: [
    {
      productId: ObjectId("..."),
      sku: String,
      name: String,
      color: String,
      size: String,
      quantity: Number,
      unitPrice: Number,
      refundAmount: Number,
      reason: String,              // "defective", "wrong_size", "customer_changed_mind"
      condition: String,           // "new", "used", "damaged"
      restockable: Boolean
    }
  ],
  
  customer: {
    id: ObjectId("..."),
    name: String,
    email: String,
    phone: String
  },
  
  refund: {
    totalAmount: Number,
    method: String,                // "original_payment", "store_credit", "exchange"
    status: String,                // "pending", "approved", "completed", "rejected"
    processedBy: ObjectId("..."),  // Employee ID
    transactionId: String
  },
  
  exchange: {
    isExchange: Boolean,
    newItems: [
      {
        sku: String,
        quantity: Number,
        price: Number
      }
    ],
    priceDifference: Number        // Positive if customer pays more, negative if refund
  },
  
  processedBy: ObjectId("..."),
  approvedBy: ObjectId("..."),
  notes: String,
  
  createdAt: Date,
  processedAt: Date,
  updatedAt: Date
}
```

**Indexes:**
```javascript
db.returns.createIndex({ "returnNumber": 1 }, { unique: true })
db.returns.createIndex({ "originalSaleId": 1 })
db.returns.createIndex({ "createdAt": -1 })
db.returns.createIndex({ "refund.status": 1 })
```

### 5. Employees Collection

```javascript
{
  _id: ObjectId("..."),
  employeeId: String,              // "EMP-001" (unique)
  
  personal: {
    firstName: String,
    lastName: String,
    email: String,                 // Unique, used for login
    phone: String,
    dateOfBirth: Date,
    address: {
      street: String,
      city: String,
      state: String,
      zipCode: String,
      country: String
    }
  },
  
  employment: {
    position: String,              // "Sales Associate", "Manager", "Admin"
    department: String,
    hireDate: Date,
    salary: Number,
    employmentType: String,        // "full-time", "part-time", "contract"
    status: String                 // "active", "on_leave", "terminated"
  },
  
  auth: {
    passwordHash: String,
    role: String,                  // "admin", "manager", "sales", "inventory_manager"
    permissions: [String],
    lastLogin: Date,
    loginAttempts: Number,
    accountLocked: Boolean,
    resetToken: String,
    resetTokenExpiry: Date
  },
  
  performance: {
    totalSales: Number,
    totalRevenue: Number,
    averageTransactionValue: Number,
    customerSatisfactionScore: Number,
    returnsHandled: Number,
    lastEvaluationDate: Date
  },
  
  schedule: [
    {
      dayOfWeek: Number,           // 0-6 (Sunday-Saturday)
      startTime: String,           // "09:00"
      endTime: String,             // "17:00"
      location: String
    }
  ],
  
  profileImage: String,            // S3 URL
  notes: String,
  
  createdBy: ObjectId("..."),
  createdAt: Date,
  updatedAt: Date
}
```

**Indexes:**
```javascript
db.employees.createIndex({ "employeeId": 1 }, { unique: true })
db.employees.createIndex({ "personal.email": 1 }, { unique: true })
db.employees.createIndex({ "auth.role": 1, "employment.status": 1 })
```

### 6. Customers Collection

```javascript
{
  _id: ObjectId("..."),
  customerId: String,              // "CUST-00001" (unique)
  
  personal: {
    firstName: String,
    lastName: String,
    email: String,
    phone: String,
    dateOfBirth: Date
  },
  
  address: {
    billing: {
      street: String,
      city: String,
      state: String,
      zipCode: String,
      country: String
    },
    shipping: {
      street: String,
      city: String,
      state: String,
      zipCode: String,
      country: String
    }
  },
  
  loyalty: {
    points: Number,
    tier: String,                  // "bronze", "silver", "gold", "platinum"
    memberSince: Date
  },
  
  purchaseHistory: {
    totalOrders: Number,
    totalSpent: Number,
    averageOrderValue: Number,
    lastPurchaseDate: Date,
    favoriteCategories: [String],
    preferredSizes: [String],
    preferredColors: [String]
  },
  
  preferences: {
    emailMarketing: Boolean,
    smsMarketing: Boolean,
    preferredContact: String       // "email", "phone", "sms"
  },
  
  aiInsights: {
    customerSegment: String,       // "high_value", "frequent", "at_risk", "new"
    predictedLifetimeValue: Number,
    churnRisk: Number,             // 0-1 probability
    recommendedProducts: [ObjectId("...")],
    lastUpdated: Date
  },
  
  notes: String,
  tags: [String],
  
  createdAt: Date,
  updatedAt: Date
}
```

**Indexes:**
```javascript
db.customers.createIndex({ "customerId": 1 }, { unique: true })
db.customers.createIndex({ "personal.email": 1 })
db.customers.createIndex({ "personal.phone": 1 })
db.customers.createIndex({ "purchaseHistory.totalSpent": -1 })
```

### 7. Purchase Orders Collection

```javascript
{
  _id: ObjectId("..."),
  poNumber: String,                // "PO-2024-00001" (unique)
  
  supplier: {
    id: ObjectId("..."),
    name: String,
    contactPerson: String,
    email: String,
    phone: String
  },
  
  items: [
    {
      productId: ObjectId("..."),
      sku: String,
      name: String,
      color: String,
      size: String,
      quantity: Number,
      unitCost: Number,
      totalCost: Number
    }
  ],
  
  financial: {
    subtotal: Number,
    tax: Number,
    shipping: Number,
    total: Number,
    amountPaid: Number,
    balance: Number
  },
  
  status: String,                  // "draft", "submitted", "approved", "received", "cancelled"
  
  dates: {
    orderDate: Date,
    expectedDelivery: Date,
    actualDelivery: Date
  },
  
  shipping: {
    method: String,
    trackingNumber: String,
    carrier: String
  },
  
  createdBy: ObjectId("..."),
  approvedBy: ObjectId("..."),
  
  receivedItems: [
    {
      sku: String,
      quantityOrdered: Number,
      quantityReceived: Number,
      receivedDate: Date,
      condition: String
    }
  ],
  
  notes: String,
  attachments: [String],           // S3 URLs
  
  createdAt: Date,
  updatedAt: Date
}
```

**Indexes:**
```javascript
db.purchaseOrders.createIndex({ "poNumber": 1 }, { unique: true })
db.purchaseOrders.createIndex({ "status": 1, "dates.orderDate": -1 })
db.purchaseOrders.createIndex({ "supplier.id": 1 })
```

### 8. AI Models Data Collection

```javascript
{
  _id: ObjectId("..."),
  modelType: String,               // "demand_forecast", "price_optimization", "image_classification"
  modelVersion: String,
  
  salesData: [
    {
      date: Date,
      sku: String,
      quantitySold: Number,
      revenue: Number,
      season: String,
      dayOfWeek: Number,
      isHoliday: Boolean,
      weatherCondition: String,
      promotionActive: Boolean
    }
  ],
  
  predictions: [
    {
      sku: String,
      date: Date,
      predictedDemand: Number,
      confidenceInterval: {
        lower: Number,
        upper: Number
      },
      recommendedStock: Number,
      generatedAt: Date
    }
  ],
  
  priceRecommendations: [
    {
      sku: String,
      currentPrice: Number,
      recommendedPrice: Number,
      expectedDemandChange: Number,
      expectedRevenueChange: Number,
      reasoning: String,
      validFrom: Date,
      validUntil: Date
    }
  ],
  
  modelMetrics: {
    accuracy: Number,
    mape: Number,                  // Mean Absolute Percentage Error
    rmse: Number,                  // Root Mean Square Error
    lastTrainingDate: Date,
    trainingDataPoints: Number
  },
  
  createdAt: Date,
  updatedAt: Date
}
```

**Indexes:**
```javascript
db.aiModels.createIndex({ "modelType": 1, "modelVersion": 1 })
db.aiModels.createIndex({ "salesData.date": -1 })
db.aiModels.createIndex({ "predictions.sku": 1, "predictions.date": -1 })
```

### 9. Notifications Collection

```javascript
{
  _id: ObjectId("..."),
  type: String,                    // "low_stock", "reorder_point", "sale_milestone", "system_alert"
  priority: String,                // "low", "medium", "high", "critical"
  
  title: String,
  message: String,
  
  relatedEntity: {
    type: String,                  // "product", "sale", "employee", "system"
    id: ObjectId("...")
  },
  
  recipients: [
    {
      employeeId: ObjectId("..."),
      role: String,
      read: Boolean,
      readAt: Date
    }
  ],
  
  actions: [
    {
      label: String,
      type: String,                // "view", "approve", "dismiss", "custom"
      url: String
    }
  ],
  
  metadata: Object,                // Additional context-specific data
  
  status: String,                  // "active", "dismissed", "resolved"
  expiresAt: Date,
  
  createdAt: Date,
  updatedAt: Date
}
```

**Indexes:**
```javascript
db.notifications.createIndex({ "recipients.employeeId": 1, "recipients.read": 1 })
db.notifications.createIndex({ "createdAt": -1 })
db.notifications.createIndex({ "type": 1, "status": 1 })
```

### 10. Audit Logs Collection

```javascript
{
  _id: ObjectId("..."),
  action: String,                  // "create", "update", "delete", "login", "logout"
  entity: String,                  // "product", "sale", "employee", "inventory"
  entityId: ObjectId("..."),
  
  performedBy: {
    employeeId: ObjectId("..."),
    name: String,
    role: String
  },
  
  changes: {
    before: Object,                // Snapshot before change
    after: Object                  // Snapshot after change
  },
  
  ipAddress: String,
  userAgent: String,
  location: String,                // Store location
  
  status: String,                  // "success", "failure"
  errorMessage: String,
  
  timestamp: Date
}
```

**Indexes:**
```javascript
db.auditLogs.createIndex({ "timestamp": -1 })
db.auditLogs.createIndex({ "performedBy.employeeId": 1, "timestamp": -1 })
db.auditLogs.createIndex({ "entity": 1, "entityId": 1, "timestamp": -1 })
```

## Redis Cache Structure

### Session Storage
```
Key Pattern: session:{sessionId}
Value: JSON object with user session data
TTL: 1 hour
```

### Cart Storage
```
Key Pattern: cart:{sessionId}
Value: JSON array of cart items
TTL: 24 hours
```

### API Response Cache
```
Key Pattern: api:{endpoint}:{params_hash}
Value: JSON response
TTL: 5 minutes
```

### Inventory Cache
```
Key Pattern: inventory:{sku}
Value: Current stock quantity
TTL: 1 minute (frequently updated)
```

## Relationships Diagram

```
Products (1) ←→ (Many) Inventory
Products (1) ←→ (Many) Sales.items
Employees (1) ←→ (Many) Sales
Customers (1) ←→ (Many) Sales
Sales (1) ←→ (Many) Returns
Products (1) ←→ (Many) PurchaseOrders.items
Suppliers (1) ←→ (Many) PurchaseOrders
Employees (1) ←→ (Many) AuditLogs
```

## Sample Queries

### Get Low Stock Items
```javascript
db.inventory.aggregate([
  {
    $match: {
      $expr: { $lte: ["$stock.quantity", "$reorderPoint"] }
    }
  },
  {
    $lookup: {
      from: "products",
      localField: "sku",
      foreignField: "variations.sku",
      as: "product"
    }
  },
  {
    $project: {
      sku: 1,
      "stock.quantity": 1,
      reorderPoint: 1,
      "product.name": 1,
      "product.variations": 1
    }
  }
])
```

### Daily Sales Report
```javascript
db.sales.aggregate([
  {
    $match: {
      createdAt: {
        $gte: new Date(new Date().setHours(0, 0, 0, 0)),
        $lt: new Date(new Date().setHours(23, 59, 59, 999))
      },
      status: "completed"
    }
  },
  {
    $group: {
      _id: null,
      totalSales: { $sum: 1 },
      totalRevenue: { $sum: "$financial.total" },
      averageOrderValue: { $avg: "$financial.total" }
    }
  }
])
```

### Top Selling Products
```javascript
db.sales.aggregate([
  { $match: { status: "completed" } },
  { $unwind: "$items" },
  {
    $group: {
      _id: "$items.sku",
      totalQuantity: { $sum: "$items.quantity" },
      totalRevenue: { $sum: "$items.subtotal" }
    }
  },
  { $sort: { totalQuantity: -1 } },
  { $limit: 10 },
  {
    $lookup: {
      from: "products",
      localField: "_id",
      foreignField: "variations.sku",
      as: "product"
    }
  }
])
```

---

**Next Steps**: API endpoints documentation and implementation code.
