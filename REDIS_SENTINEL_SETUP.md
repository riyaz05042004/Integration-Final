# Redis Sentinel High Availability Setup

## Overview
All services now connect through **Redis Sentinel** for automatic failover and high availability.

## Configuration Changes

### Services Updated:
- ✅ **Status_Tracking** - Uses Sentinel
- ✅ **Can_ser** - Uses Sentinel  
- ✅ **dftp** - Uses Sentinel with custom RedisConfig

### Sentinel Configuration:
- **Master Name**: `mymaster`
- **Sentinel Nodes**: `localhost:26379,localhost:26380,localhost:26381`

## Redis Sentinel Setup

### 1. Start Redis Master & Slaves
```bash
# Master (port 6379)
redis-server --port 6379

# Slave 1 (port 6380)
redis-server --port 6380 --replicaof localhost 6379

# Slave 2 (port 6381)  
redis-server --port 6381 --replicaof localhost 6379
```

### 2. Start Redis Sentinels
```bash
# Sentinel 1 (port 26379)
redis-sentinel sentinel1.conf

# Sentinel 2 (port 26380)
redis-sentinel sentinel2.conf

# Sentinel 3 (port 26381)
redis-sentinel sentinel3.conf
```

### 3. Sentinel Configuration File (sentinel.conf)
```
port 26379
sentinel monitor mymaster localhost 6379 2
sentinel down-after-milliseconds mymaster 5000
sentinel failover-timeout mymaster 10000
sentinel parallel-syncs mymaster 1
```

## Failover Benefits

### Before (Direct Connection):
```
Service → redis-master:6379
```
- ❌ No failover capability
- ❌ Single point of failure
- ❌ Manual intervention required

### After (Sentinel Connection):
```
Service → Sentinel → Current Master
```
- ✅ **Automatic failover** when master fails
- ✅ **High availability** with multiple Redis instances
- ✅ **Zero downtime** during failover
- ✅ **Automatic master discovery**

## Failover Process

1. **Master Failure Detection**: Sentinels detect master is down
2. **Quorum Decision**: 2 out of 3 sentinels agree (configurable)
3. **Automatic Promotion**: One slave becomes new master
4. **Service Reconnection**: Applications automatically connect to new master
5. **Stream Continuity**: Redis streams continue without data loss

## Testing Failover

### 1. Simulate Master Failure
```bash
# Kill current master
redis-cli -p 6379 DEBUG SEGFAULT
```

### 2. Monitor Sentinel Logs
```bash
# Watch sentinel promote new master
tail -f sentinel.log
```

### 3. Verify Services Continue Working
- Status messages still flow through Redis streams
- No application restarts required
- Automatic reconnection to new master

## Service Configuration Summary

### Status_Tracking
```properties
spring.data.redis.sentinel.master=mymaster
spring.data.redis.sentinel.nodes=localhost:26379,localhost:26380,localhost:26381
```

### Can_ser  
```yaml
spring:
  data:
    redis:
      sentinel:
        master: mymaster
        nodes: localhost:26379,localhost:26380,localhost:26381
```

### dftp
```properties
spring.data.redis.sentinel.master=mymaster
spring.data.redis.sentinel.nodes=localhost:26379,localhost:26380,localhost:26381
```

## High Availability Achieved ✅

Your Redis setup now provides:
- **Automatic failover** without manual intervention
- **Zero downtime** during Redis master failures  
- **Data persistence** across failover events
- **Seamless service operation** during Redis issues