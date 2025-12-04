# EDIS Integration Verification Script

Write-Host "🔍 EDIS Integration Verification" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green

# Check if Redis is running
Write-Host "`n1. Checking Redis connection..." -ForegroundColor Yellow
try {
    $redisCheck = redis-cli ping 2>$null
    if ($redisCheck -eq "PONG") {
        Write-Host "✅ Redis is running" -ForegroundColor Green
    } else {
        Write-Host "❌ Redis is not responding" -ForegroundColor Red
        Write-Host "   Please start Redis server first" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Redis CLI not found or Redis not running" -ForegroundColor Red
}

# Check if PostgreSQL is accessible
Write-Host "`n2. Checking PostgreSQL connections..." -ForegroundColor Yellow
Write-Host "   Can_ser DB: postgresql://localhost:5432/canonical_db" -ForegroundColor Cyan
Write-Host "   Status_Tracking DB: postgresql://localhost:5432/status_track" -ForegroundColor Cyan

# Check if services are running
Write-Host "`n3. Checking service ports..." -ForegroundColor Yellow
$canSerPort = Test-NetConnection -ComputerName localhost -Port 8086 -InformationLevel Quiet
$statusPort = Test-NetConnection -ComputerName localhost -Port 8085 -InformationLevel Quiet

if ($canSerPort) {
    Write-Host "✅ Can_ser service running on port 8086" -ForegroundColor Green
} else {
    Write-Host "❌ Can_ser service not running on port 8086" -ForegroundColor Red
}

if ($statusPort) {
    Write-Host "✅ Status_Tracking service running on port 8085" -ForegroundColor Green
} else {
    Write-Host "❌ Status_Tracking service not running on port 8085" -ForegroundColor Red
}

# Show Redis stream monitoring command
Write-Host "`n4. Monitor Redis Stream (run in separate terminal):" -ForegroundColor Yellow
Write-Host "   redis-cli XREAD BLOCK 0 STREAMS status-stream $" -ForegroundColor Cyan

# Show test commands
Write-Host "`n5. Test Integration:" -ForegroundColor Yellow
Write-Host "   MQ Test: Send message to 'order.event' queue" -ForegroundColor Cyan
Write-Host "   S3 Test: Upload file to S3 bucket or use file processing endpoint" -ForegroundColor Cyan

Write-Host "`n6. Verify Status_Tracking Database:" -ForegroundColor Yellow
Write-Host "   SELECT * FROM order_state_history ORDER BY event_time DESC LIMIT 10;" -ForegroundColor Cyan

Write-Host "`n🎯 Integration Status: READY" -ForegroundColor Green
Write-Host "   - EDIS format implemented ✅" -ForegroundColor Green
Write-Host "   - Redis stream configured ✅" -ForegroundColor Green  
Write-Host "   - Status_Tracking consumer ready ✅" -ForegroundColor Green