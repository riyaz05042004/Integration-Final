# Schema Update Summary - File ID and Order ID Changes

## Date: December 3, 2025

## Changes Made

### 1. **Removed `orderId` Field**
   - ❌ Deleted `orderId` (String, auto-generated ODR1, ODR2...) 
   - ❌ Deleted `OrderIdGenerator` service
   - ❌ Deleted `canonical_order_seq` sequence

### 2. **Added `fileId` Field**
   - ✅ Added `file_id UUID` column to `canonical_trades`
   - ✅ Added index: `idx_file_id`

### 3. **Updated Field Usage Logic**

#### **For MQ Flow:**
```java
canonical.setRawOrderId(rawOrderId);  // UUID from ingestion (order_id from raw_orders)
canonical.setFileId(null);            // null for MQ
canonical.setOrderSource("MQ");
```

#### **For S3 Flow:**
```java
UUID fileId = UUID.randomUUID();      // Batch ID (represents the file upload)
trades.forEach(trade -> {
    trade.setFileId(fileId);          // Same for all trades in file
    trade.setRawOrderId(UUID.randomUUID());  // Unique UUID per trade
    trade.setOrderSource("S3");
});
```

## Field Definitions

| Field | MQ Flow | S3 Flow | Purpose |
|-------|---------|---------|---------|
| `raw_order_id` | From ingestion (`raw_orders.id`) | Generated UUID per trade | Unique order identifier |
| `file_id` | `null` | From ingestion (batch ID) | Groups trades from same file |
| `order_source` | `"MQ"` | `"S3"` | Source channel |
| `transaction_id` | Business transaction ID | Business transaction ID | From trade data |

## Composite Key

Unique constraint remains: `(raw_order_id, transaction_id)`
- Allows same `transaction_id` from different sources
- Each trade has unique `raw_order_id`

## Modified Files

### Java Code:
1. `CanonicalTrade.java` - Added `fileId` field, removed `orderId`
2. `OrderEventMqListener.java` - Sets `rawOrderId` from ingestion, `fileId = null`
3. `S3FileMetadataListener.java` - Generates `fileId` for batch, passes to processing
4. `TradeProcessingService.java` - Sets `fileId` and generates `rawOrderId` per trade

### Database:
1. `schema.sql` - Updated with `file_id` column, removed `order_id` and sequence
2. `migration_update_schema.sql` - New migration script

### Deleted:
1. `OrderIdGenerator.java` - No longer needed

## How to Run Migration

### Option 1: PowerShell Script
```powershell
.\run_migration.ps1
```

### Option 2: Manual
```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -d canonical_db -f migration_update_schema.sql
```

## Verification Queries

### Check Schema:
```sql
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'canonical_trades' 
  AND column_name IN ('raw_order_id', 'file_id', 'order_source')
ORDER BY ordinal_position;
```

### Check MQ vs S3 Trades:
```sql
-- MQ trades (file_id should be null)
SELECT id, raw_order_id, file_id, order_source, transaction_id
FROM canonical_trades
WHERE order_source = 'MQ';

-- S3 trades (file_id should be populated, multiple trades per file_id)
SELECT file_id, COUNT(*) as trade_count
FROM canonical_trades
WHERE order_source = 'S3'
GROUP BY file_id;
```

## Testing Checklist

- [ ] Run migration script (`run_migration.ps1`)
- [ ] Rebuild Can_ser: `mvn clean compile`
- [ ] Start Can_ser service
- [ ] Test MQ flow: Send order via MQ
  - Verify `raw_order_id` is set from ingestion
  - Verify `file_id` is null
  - Verify `order_source = 'MQ'`
- [ ] Test S3 flow: Upload file to S3
  - Verify all trades have same `file_id`
  - Verify each trade has unique `raw_order_id`
  - Verify `order_source = 'S3'`
- [ ] Verify composite key: Same `transaction_id` can exist from MQ and S3

## Next Steps

1. **Run the migration:** Execute `run_migration.ps1`
2. **Restart all services:**
   - Central Event Publisher
   - dftp (Order Ingestion)
   - Trade Simulator
   - Can_ser (Canonical Service)
3. **Test dual-mode processing**
4. **Verify database records**
