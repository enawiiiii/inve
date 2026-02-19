# Quick Start Guide - Mobile Barcode Scanning

## For Users

### First Time Setup

1. **Open POS on Mobile Device**:
   - Use any modern browser (Chrome, Safari, Firefox)
   - Navigate to: `https://your-store-url/pos`

2. **Grant Camera Permission**:
   - Click "📷 Scan Barcode"
   - Tap "Allow" when prompted for camera access
   - Grant permission to continue

3. **Start Scanning**:
   - Point camera at barcode
   - Hold steady for 1-2 seconds
   - Listen for beep sound
   - Product automatically adds to cart

### Quick Reference

| Feature | Key | Description |
|---------|-----|-------------|
| Start Scanner | 📷 Button | Opens camera on mobile |
| Manual Input | Text Box | Type 13-digit barcode |
| Add Item | Enter/Button | Adds to cart |
| Remove Item | 🗑️ Icon | Removes from cart |
| Checkout | 💰 Button | Completes purchase |

---

## For Developers

### Installation (5 minutes)

```bash
# 1. Navigate to client directory
cd client

# 2. Install dependencies
npm install

# 3. Start development server
npm start

# 4. Open browser
# Desktop: http://localhost:3000
# Mobile: http://YOUR_IP:3000
```

### Code Example

```javascript
import BarcodeScannerService from '../services/barcodeScannerService';
import BarcodeUtilityService from '../services/barcodeUtilityService';

const scanner = new BarcodeScannerService();

// Initialize scanner
await scanner.initialize(
  document.getElementById('scanner-container'),
  (result) => {
    console.log('Scanned:', result.code);
    // Add to cart logic
  },
  (error) => {
    console.error('Error:', error);
  }
);

// Or validate a barcode
const validation = BarcodeUtilityService.validateFormat('9780201379624');
console.log(validation); // { valid: true, format: 'EAN-13', length: 13 }
```

### Testing Barcodes

```javascript
// Generate test barcode
const testBarcode = BarcodeUtilityService.generateEAN13('DRESS001');
console.log(testBarcode); // Valid EAN-13

// Search for product
const result = await BarcodeUtilityService.searchByBarcode(testBarcode);
console.log(result); // { success: true, product: {...}, variation: {...} }

// Find duplicates
const duplicates = BarcodeUtilityService.findDuplicates(allProducts);
if (duplicates.length > 0) {
  console.warn('Found duplicates:', duplicates);
}
```

### API Quick Reference

#### Get Product by Barcode
```javascript
// GET /api/v1/products/barcode/9780201379624
const response = await fetch('/api/v1/products/barcode/9780201379624');
const data = await response.json();
// Returns: { success: true, data: { product, variation } }
```

#### Update Barcode
```javascript
// PUT /api/v1/products/:id/barcode
const response = await fetch(`/api/v1/products/${productId}/barcode`, {
  method: 'PUT',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    sku: 'DRESS001-RED-38',
    newBarcode: '9780201379625'
  })
});
const data = await response.json();
// Returns: { success: true, data: { ... } }
```

---

## Troubleshooting Guide

### Issue: Camera Not Working

**Step 1**: Check permissions
```javascript
const available = await BarcodeScannerService.isCameraAvailable();
console.log(available); // Should be true
```

**Step 2**: Check browser support
- Chrome ✅ (Latest)
- Firefox ✅ (Latest)
- Safari ✅ (v14.5+)
- Edge ✅ (Latest)

**Step 3**: Verify HTTPS
- Development: HTTP OK
- Production: HTTPS required

### Issue: Barcode Not Detected

| Problem | Solution |
|---------|----------|
| Bad lighting | Increase light, use flashlight |
| Too far/close | Keep 10-20 cm distance |
| Blurry | Hold steady, avoid motion |
| Wrong angle | Point perpendicular to barcode |
| Invalid format | Check digit count, try manual input |

### Issue: "Barcode already exists"

```javascript
// Find duplicate
const duplicates = BarcodeUtilityService.findDuplicates(products);
console.log(duplicates);

// Update to new barcode
await BarcodeUtilityService.updateBarcode(
  productId,
  'DRESS001-RED-38',
  BarcodeUtilityService.generateEAN13('DRESS002')
);
```

---

## Configuration

### Mobile vs Desktop

```javascript
const isMobile = BarcodeScannerService.getDeviceType() === 'mobile';

const options = {
  frequency: isMobile ? 5 : 10,          // Lower = better battery
  drawBoundingBox: !isMobile,             // Disable on mobile
  facingMode: isMobile ? 'environment' : 'environment'
};
```

### Scanner Settings

```javascript
// High accuracy (slower but more reliable)
{
  frequency: 5,
  locator: { halfSample: false, patchSize: 'large' },
  numOfWorkers: 0
}

// High speed (faster but less reliable)
{
  frequency: 20,
  locator: { halfSample: true, patchSize: 'small' },
  numOfWorkers: 4
}
```

---

## Common Tasks

### Add New Product with Barcode

```javascript
const productData = {
  name: "Summer Dress",
  productCode: "DRESS001",
  basePrice: 49.99,
  variations: [
    {
      color: "Red",
      size: "38",
      barcode: "9780201379624",  // 13-digit EAN-13
      price: 49.99,
      stock: 10
    },
    {
      color: "Blue",
      size: "40",
      barcode: "9780201379625",  // Different for each variation
      price: 49.99,
      stock: 15
    }
  ]
};

const response = await api.post('/products', productData);
```

### Validate All Barcodes

```javascript
const stats = BarcodeUtilityService.calculateStatistics(products);
console.log(stats);
// Output:
// {
//   totalBarcodes: 50,
//   validBarcodes: 48,
//   invalidBarcodes: 2,
//   duplicates: 1,
//   formats: { 'EAN-13': 47, 'Code128': 1, 'Code39': 2 }
// }
```

### Generate Unique Barcodes

```javascript
// Method 1: Auto-generate from product data
const barcode1 = BarcodeUtilityService.generateUniqueBarcode('DRESS001', 'Red', '38');

// Method 2: Manual EAN-13 generation
const barcode2 = BarcodeUtilityService.generateEAN13('PREFIX123');

// Both return valid 13-digit EAN-13 codes
console.log(barcode1); // e.g., "5847219364829"
console.log(barcode2); // e.g., "5920134750487"
```

---

## Performance Tips

### Optimize for Mobile

```javascript
// Cache products on first load
const [products, setProducts] = useState([]);
const productsRef = useRef(null);

const loadProducts = async () => {
  if (productsRef.current) return; // Use cache
  
  const response = await api.get('/products');
  const data = response.data.data.products;
  
  setProducts(data);
  productsRef.current = data;
};

// Use indexed barcode lookup
const createBarcodeIndex = (products) => {
  const index = {};
  products.forEach(p => {
    p.variations.forEach(v => {
      index[v.barcode] = { product: p, variation: v };
    });
  });
  return index;
};

const barcodeIndex = createBarcodeIndex(products);
```

### Reduce API Calls

```javascript
// Batch update barcodes instead of individual calls
const barcodes = [
  { sku: 'SKU1', barcode: '123' },
  { sku: 'SKU2', barcode: '456' }
];

// Future endpoint
await api.post('/products/barcodes/update', { updates: barcodes });
```

---

## Next Steps

1. **Test on Real Device**: Open POS on mobile device, test scanning
2. **Verify Barcodes**: Check all products have valid barcodes
3. **Train Users**: Show POS operators how to scan
4. **Monitor": Check error logs for scanning issues
5. **Optimize**: Adjust settings based on user feedback

---

## Documentation

- 📖 [Full Guide](./BARCODE_MOBILE_SCANNING_GUIDE.md)
- 🛠️ [API Documentation](./API_DOCUMENTATION.md)
- 📊 [Database Schema](./DATABASE_SCHEMA.md)

---

**Version**: 1.0.0  
**Last Updated**: February 2024
