# Barcode System Migration Guide

## Pre-Migration Checklist

Before migrating to the new barcode scanning system, complete the following:

- [ ] Backup existing product database
- [ ] Export current barcode list
- [ ] Document current barcode format
- [ ] List all products with variations
- [ ] Identify duplicate barcodes (if any)
- [ ] Test on staging environment first
- [ ] Schedule migration during off-hours
- [ ] Notify all POS operators
- [ ] Train operators on new system

---

## Step 1: Analyze Current Barcodes

### Export Current Barcodes

```javascript
// Script to analyze current barcodes
const analyzeBarcodes = (products) => {
  const analysis = {
    total: 0,
    byFormat: {},
    duplicates: [],
    invalid: [],
    statistics: {}
  };

  const barcodeMap = {};

  products.forEach(product => {
    if (product.variations) {
      product.variations.forEach(variation => {
        const barcode = variation.barcode;
        analysis.total++;

        // Check for duplicates
        if (barcodeMap[barcode]) {
          barcodeMap[barcode].count++;
        } else {
          barcodeMap[barcode] = { count: 1, products: [] };
        }
        barcodeMap[barcode].products.push({
          productId: product._id,
          productName: product.name,
          sku: variation.sku
        });

        // Check format
        const validation = BarcodeUtilityService.validateFormat(barcode);
        if (!validation.valid) {
          analysis.invalid.push({ barcode, error: validation.error, product: product.name });
        } else {
          analysis.byFormat[validation.format] = (analysis.byFormat[validation.format] || 0) + 1;
        }
      });
    }
  });

  // Find duplicates
  Object.entries(barcodeMap).forEach(([barcode, data]) => {
    if (data.count > 1) {
      analysis.duplicates.push({ barcode, count: data.count, products: data.products });
    }
  });

  analysis.statistics = {
    totalProducts: products.length,
    totalVariations: analysis.total,
    validPercentage: ((analysis.total - analysis.invalid.length) / analysis.total * 100).toFixed(2),
    duplicateCount: analysis.duplicates.length,
    supportedFormats: Object.keys(analysis.byFormat)
  };

  return analysis;
};

// Run analysis
const report = analyzeBarcodes(products);
console.log(report);

// Export report
const fs = require('fs');
fs.writeFileSync('barcode-analysis.json', JSON.stringify(report, null, 2));
```

### Review Analysis Results

```json
{
  "total": 150,
  "byFormat": {
    "EAN-13": 120,
    "Code128": 20,
    "Custom": 10
  },
  "duplicates": [
    {
      "barcode": "9780201379624",
      "count": 2,
      "products": [
        { "productName": "Red Dress", "sku": "DRESS001-RED-38" },
        { "productName": "Blue Dress", "sku": "DRESS001-BLUE-38" }
      ]
    }
  ],
  "invalid": [
    {
      "barcode": "INVALID123",
      "error": "Invalid barcode format",
      "product": "Summer Dress"
    }
  ],
  "statistics": {
    "totalProducts": 50,
    "totalVariations": 150,
    "validPercentage": "98.67%",
    "duplicateCount": 1,
    "supportedFormats": ["EAN-13", "Code128", "Custom"]
  }
}
```

---

## Step 2: Generate New Barcodes

### Method 1: Auto-Generate for Missing Barcodes

```javascript
// Generate barcodes for products without them
const generateMissingBarcodes = async (products) => {
  const updates = [];

  for (const product of products) {
    for (const variation of product.variations) {
      if (!variation.barcode || variation.barcode === '') {
        // Generate unique barcode
        const newBarcode = BarcodeUtilityService.generateUniqueBarcode(
          product.productCode,
          variation.color,
          variation.size
        );

        updates.push({
          productId: product._id,
          sku: variation.sku,
          newBarcode: newBarcode
        });
      }
    }
  }

  console.log(`Generated ${updates.length} missing barcodes`);
  return updates;
};

// Execute generation
const missingBarcodes = await generateMissingBarcodes(products);
console.log(missingBarcodes);
```

### Method 2: Replace Duplicates

```javascript
// Replace duplicate barcodes
const replaceDuplicates = (analysis) => {
  const replacements = [];

  analysis.duplicates.forEach(({ barcode, products }) => {
    // Keep first, replace others
    products.slice(1).forEach((productData, index) => {
      const newBarcode = BarcodeUtilityService.generateEAN13(
        `DUP${index + Date.now()}`
      );

      replacements.push({
        productId: productData.productId,
        sku: productData.sku,
        oldBarcode: barcode,
        newBarcode: newBarcode
      });
    });
  });

  console.log(`Replacing ${replacements.length} duplicate barcodes`);
  return replacements;
};

const replacements = replaceDuplicates(analysis);
```

### Method 3: Convert Invalid Formats

```javascript
// Convert invalid barcodes to valid EAN-13
const fixInvalidBarcodes = (analysis) => {
  const fixes = [];

  analysis.invalid.forEach(({ barcode, product }) => {
    // Generate valid EAN-13 from existing barcode
    const newBarcode = BarcodeUtilityService.generateEAN13(barcode);

    fixes.push({
      oldBarcode: barcode,
      newBarcode: newBarcode,
      product: product,
      reason: 'Invalid format conversion'
    });
  });

  console.log(`Fixing ${fixes.length} invalid barcodes`);
  return fixes;
};

const fixes = fixInvalidBarcodes(analysis);
```

---

## Step 3: Execute Migration

### Data Migration Script

```javascript
// Migration executor
const executeMigration = async (updates, batchSize = 10) => {
  const results = {
    success: 0,
    failed: 0,
    errors: []
  };

  // Process in batches
  for (let i = 0; i < updates.length; i += batchSize) {
    const batch = updates.slice(i, i + batchSize);

    for (const update of batch) {
      try {
        const response = await api.put(
          `/products/${update.productId}/barcode`,
          {
            sku: update.sku,
            newBarcode: update.newBarcode
          }
        );

        if (response.data.success) {
          results.success++;
          console.log(`✅ Updated ${update.sku}: ${update.oldBarcode} → ${update.newBarcode}`);
        } else {
          results.failed++;
          results.errors.push({
            sku: update.sku,
            error: response.data.error.message
          });
        }
      } catch (error) {
        results.failed++;
        results.errors.push({
          sku: update.sku,
          error: error.message
        });
      }
    }

    // Wait between batches
    await new Promise(resolve => setTimeout(resolve, 1000));
  }

  return results;
};

// Run migration
const migrationResults = await executeMigration(updates);
console.log('Migration Results:', migrationResults);
```

### MongoDB Migration (Direct)

```javascript
// Direct MongoDB update (if you have admin access)
const mongoose = require('mongoose');
const Product = require('./models/Product');

const migrateDatabase = async (updates) => {
  const session = await mongoose.startSession();
  session.startTransaction();

  try {
    for (const update of updates) {
      await Product.updateOne(
        {
          _id: update.productId,
          'variations.sku': update.sku
        },
        {
          $set: {
            'variations.$.barcode': update.newBarcode
          }
        },
        { session }
      );
    }

    await session.commitTransaction();
    console.log(`✅ Migration complete: ${updates.length} barcodes updated`);
  } catch (error) {
    await session.abortTransaction();
    console.error('❌ Migration failed:', error);
  } finally {
    session.endSession();
  }
};

await migrateDatabase(updates);
```

---

## Step 4: Validate Migration

### Validation Script

```javascript
// Validate after migration
const validateMigration = async (products) => {
  const validation = {
    totalChecked: 0,
    issues: [],
    duplicates: [],
    success: true
  };

  const barcodeMap = {};

  for (const product of products) {
    for (const variation of product.variations) {
      validation.totalChecked++;
      const barcode = variation.barcode;

      // Check format
      const formatValidation = BarcodeUtilityService.validateFormat(barcode);
      if (!formatValidation.valid) {
        validation.issues.push({
          product: product.name,
          sku: variation.sku,
          barcode: barcode,
          error: formatValidation.error
        });
        validation.success = false;
      }

      // Check duplicates
      if (barcodeMap[barcode]) {
        validation.duplicates.push({
          barcode: barcode,
          products: [
            { product: barcodeMap[barcode].product, sku: barcodeMap[barcode].sku },
            { product: product.name, sku: variation.sku }
          ]
        });
        validation.success = false;
      } else {
        barcodeMap[barcode] = { product: product.name, sku: variation.sku };
      }
    }
  }

  return validation;
};

const validationResult = await validateMigration(products);

if (validationResult.success) {
  console.log(`✅ Validation passed! All ${validationResult.totalChecked} barcodes are valid`);
} else {
  console.log(`⚠️ Issues found:`, validationResult.issues);
  console.log(`📋 Duplicates found:`, validationResult.duplicates);
}
```

---

## Step 5: Train Staff

### POS Operator Training

```markdown
## Mobile Barcode Scanning - Operator Guide

### Setup (First Time)
1. Open POS on mobile device
2. Click "📷 Scan Barcode"
3. Grant camera permission
4. Scanner is now ready

### Scanning
1. Hold phone near barcode
2. Distance: 10-20 cm
3. Keep steady (1-2 seconds)
4. Listen for beep sound
5. Check product was added

### If Scanning Fails
1. Check lighting
2. Try different angle
3. Hold phone steadier
4. Or manually enter barcode

### Troubleshooting
- Bad lighting? Use flashlight
- Blurry? Hold steady
- Product not found? Check if barcode exists
- Still not working? Use manual input
```

### System Administrator Training

```markdown
## Barcode System Administration

### Daily Tasks
- Monitor scanning success rates
- Check for error messages
- Validate incoming products

### Weekly Tasks
- Review barcode statistics
- Check for duplicates
- Update invalid barcodes

### Monthly Tasks
- Analyze scanning patterns
- Optimize settings
- Generate reports

### Troubleshooting
- Use BarcodeUtilityService for analysis
- Check database logs
- Validate barcode formats
- Update products as needed
```

---

## Step 6: Rollback Plan

If issues occur during or after migration:

### Rollback Script

```javascript
// Rollback migration
const rollbackMigration = async (originalBarcodes) => {
  const rollbacks = [];

  for (const barcode of originalBarcodes) {
    try {
      const response = await api.put(
        `/products/${barcode.productId}/barcode`,
        {
          sku: barcode.sku,
          newBarcode: barcode.originalBarcode
        }
      );

      if (response.data.success) {
        rollbacks.push({ sku: barcode.sku, status: 'success' });
      }
    } catch (error) {
      rollbacks.push({ sku: barcode.sku, status: 'failed', error: error.message });
    }
  }

  return rollbacks;
};

// Execute rollback if needed
if (problemsDetected) {
  console.log('⚠️ Rolling back migration...');
  const rollbackResults = await rollbackMigration(originalBarcodes);
  console.log('Rollback complete:', rollbackResults);
}
```

### Database Backup Restore

```bash
# Restore from MongoDB backup
mongorestore --uri "mongodb://localhost:27017/dress_store_inventory" \
  --dir=/path/to/backup/dress_store_inventory

# Or restore specific collection
mongorestore --uri "mongodb://localhost:27017/dress_store_inventory" \
  --collection=products \
  /path/to/backup/products.bson
```

---

## Post-Migration Checklist

After successful migration:

- [ ] All barcodes validated and valid
- [ ] No duplicate barcodes exist
- [ ] Staff trained on new system
- [ ] Test scanning on multiple devices
- [ ] Test across all product categories
- [ ] Verify checkout process
- [ ] Monitor for issues 24 hours
- [ ] Archive migration logs
- [ ] Update documentation
- [ ] Announce successful migration

---

## Migration Report Template

```json
{
  "migrationDate": "2024-02-19",
  "duration": "2 hours",
  "status": "success",
  "statistics": {
    "productsProcessed": 50,
    "variationsProcessed": 150,
    "barcodesMigrated": 140,
    "newBarcodesGenerated": 10,
    "duplicatesFixed": 2,
    "invalidBarcodesFixed": 8
  },
  "results": {
    "successful": 150,
    "failed": 0,
    "successRate": "100%"
  },
  "issues": [],
  "nextSteps": [
    "Train all POS operators",
    "Monitor scanning success rates",
    "Collect user feedback"
  ],
  "notes": "Migration completed successfully with no issues"
}
```

---

## Support

If you encounter issues during migration:

1. **Check logs**: Review error messages
2. **Run validation**: Use validateMigration script
3. **Contact support**: Provide migration report
4. **Rollback if needed**: Execute rollback script

---

**Document Version**: 1.0.0  
**Last Updated**: February 2024  
**Status**: Ready for Production
