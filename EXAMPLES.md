# ContextForge MCP Gateway - Usage Examples

This document provides practical examples of using the ContextForge MCP Gateway demo.

## Table of Contents

1. [Basic Setup](#basic-setup)
2. [Gateway Operations](#gateway-operations)
3. [Server Management](#server-management)
4. [Tool Execution](#tool-execution)
5. [Advanced Usage](#advanced-usage)
6. [Integration Examples](#integration-examples)

## Basic Setup

### Generate Authentication Token

```bash
# Generate a bearer token for API access
export MCPGATEWAY_BEARER_TOKEN=$(python3 -m mcpgateway.utils.create_jwt_token \
  --username admin@example.com \
  --exp 10000 \
  --secret my-test-key)

echo "Token: $MCPGATEWAY_BEARER_TOKEN"
```

### Set Gateway URL

```bash
export GATEWAY_URL="http://localhost:4444"
```

## Gateway Operations

### Check Gateway Version

```bash
curl -s -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  $GATEWAY_URL/version | jq
```

**Response:**
```json
{
  "version": "1.0.0",
  "name": "mcp-context-forge-gateway"
}
```

### List All Gateways

```bash
curl -s -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  $GATEWAY_URL/gateways | jq
```

## Server Management

### Register a New MCP Server

```bash
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "server": {
      "name": "time_server",
      "description": "Time and timezone tools",
      "transport_type": "stdio",
      "command": "python3",
      "args": ["mcp-server/server.py"]
    }
  }' \
  $GATEWAY_URL/servers | jq
```

### List All Registered Servers

```bash
curl -s -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  $GATEWAY_URL/servers | jq
```

**Response:**
```json
[
  {
    "name": "time_server",
    "description": "Time and timezone tools",
    "status": "active",
    "tools_count": 5
  }
]
```

### Get Server Details

```bash
curl -s -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  $GATEWAY_URL/servers/time_server | jq
```

## Tool Execution

### List All Available Tools

```bash
curl -s -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  $GATEWAY_URL/tools | jq
```

### Example 1: Get Current Time (ISO Format)

```bash
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tool": "get_current_time",
    "arguments": {
      "format": "iso",
      "timezone": "UTC"
    }
  }' \
  $GATEWAY_URL/tools/call | jq
```

**Response:**
```json
{
  "result": {
    "time": "2024-01-15T10:30:45.123456+00:00",
    "timezone": "UTC",
    "format": "iso",
    "utc_offset": "+0000"
  }
}
```

### Example 2: Get Current Time (Readable Format)

```bash
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tool": "get_current_time",
    "arguments": {
      "format": "readable",
      "timezone": "America/New_York"
    }
  }' \
  $GATEWAY_URL/tools/call | jq
```

**Response:**
```json
{
  "result": {
    "time": "Monday, January 15, 2024 at 05:30:45 AM EST",
    "timezone": "America/New_York",
    "format": "readable",
    "utc_offset": "-0500"
  }
}
```

### Example 3: Convert Timezone

```bash
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tool": "convert_timezone",
    "arguments": {
      "time_string": "2024-01-15T10:30:00",
      "from_timezone": "UTC",
      "to_timezone": "Asia/Tokyo"
    }
  }' \
  $GATEWAY_URL/tools/call | jq
```

**Response:**
```json
{
  "result": {
    "original_time": "2024-01-15T10:30:00",
    "original_timezone": "UTC",
    "converted_time": "2024-01-15T19:30:00+09:00",
    "target_timezone": "Asia/Tokyo",
    "readable": "Monday, January 15, 2024 at 07:30:00 PM JST"
  }
}
```

### Example 4: Calculate Time Difference

```bash
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tool": "calculate_time_diff",
    "arguments": {
      "start_time": "2024-01-15T10:00:00Z",
      "end_time": "2024-01-15T15:30:00Z",
      "unit": "hours"
    }
  }' \
  $GATEWAY_URL/tools/call | jq
```

**Response:**
```json
{
  "result": {
    "start_time": "2024-01-15T10:00:00Z",
    "end_time": "2024-01-15T15:30:00Z",
    "difference": 5.5,
    "unit": "hours",
    "human_readable": "5:30:00"
  }
}
```

### Example 5: List Timezones by Region

```bash
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tool": "list_timezones",
    "arguments": {
      "region": "Europe"
    }
  }' \
  $GATEWAY_URL/tools/call | jq
```

**Response:**
```json
{
  "result": {
    "total_count": 58,
    "region_filter": "Europe",
    "timezones": [
      "Europe/Amsterdam",
      "Europe/Athens",
      "Europe/Berlin",
      "Europe/Brussels",
      "Europe/London",
      "Europe/Paris",
      "..."
    ],
    "note": "Showing first 50 results"
  }
}
```

### Example 6: Add Time Duration

```bash
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tool": "add_time",
    "arguments": {
      "base_time": "now",
      "days": 7,
      "hours": 3,
      "minutes": 30
    }
  }' \
  $GATEWAY_URL/tools/call | jq
```

**Response:**
```json
{
  "result": {
    "base_time": "2024-01-15T10:30:00+00:00",
    "added_duration": {
      "days": 7,
      "hours": 3,
      "minutes": 30,
      "seconds": 0
    },
    "result_time": "2024-01-22T14:00:00+00:00",
    "human_readable": "Monday, January 22, 2024 at 02:00:00 PM UTC"
  }
}
```

## Advanced Usage

### Batch Tool Execution

Execute multiple tools in sequence:

```bash
#!/bin/bash

# Get current time in multiple timezones
for tz in "UTC" "America/New_York" "Europe/London" "Asia/Tokyo"; do
  echo "Time in $tz:"
  curl -s -X POST \
    -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
      \"tool\": \"get_current_time\",
      \"arguments\": {
        \"format\": \"readable\",
        \"timezone\": \"$tz\"
      }
    }" \
    $GATEWAY_URL/tools/call | jq -r '.result.time'
  echo ""
done
```

### Error Handling

```bash
# Example of handling errors
response=$(curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tool": "invalid_tool",
    "arguments": {}
  }' \
  $GATEWAY_URL/tools/call)

if echo "$response" | jq -e '.error' > /dev/null; then
  echo "Error occurred:"
  echo "$response" | jq '.error'
else
  echo "Success:"
  echo "$response" | jq '.result'
fi
```

## Integration Examples

### Python Integration

```python
import requests
import os

class TimeClient:
    def __init__(self):
        self.gateway_url = os.getenv('GATEWAY_URL', 'http://localhost:4444')
        self.token = os.getenv('MCPGATEWAY_BEARER_TOKEN')
        self.headers = {
            'Authorization': f'Bearer {self.token}',
            'Content-Type': 'application/json'
        }
    
    def get_current_time(self, timezone='UTC', format='iso'):
        response = requests.post(
            f'{self.gateway_url}/tools/call',
            headers=self.headers,
            json={
                'tool': 'get_current_time',
                'arguments': {
                    'timezone': timezone,
                    'format': format
                }
            }
        )
        return response.json()['result']
    
    def convert_timezone(self, time_string, from_tz, to_tz):
        response = requests.post(
            f'{self.gateway_url}/tools/call',
            headers=self.headers,
            json={
                'tool': 'convert_timezone',
                'arguments': {
                    'time_string': time_string,
                    'from_timezone': from_tz,
                    'to_timezone': to_tz
                }
            }
        )
        return response.json()['result']

# Usage
client = TimeClient()
result = client.get_current_time('America/New_York', 'readable')
print(result['time'])
```

### JavaScript/Node.js Integration

```javascript
const axios = require('axios');

class TimeClient {
  constructor() {
    this.gatewayUrl = process.env.GATEWAY_URL || 'http://localhost:4444';
    this.token = process.env.MCPGATEWAY_BEARER_TOKEN;
    this.headers = {
      'Authorization': `Bearer ${this.token}`,
      'Content-Type': 'application/json'
    };
  }

  async getCurrentTime(timezone = 'UTC', format = 'iso') {
    const response = await axios.post(
      `${this.gatewayUrl}/tools/call`,
      {
        tool: 'get_current_time',
        arguments: { timezone, format }
      },
      { headers: this.headers }
    );
    return response.data.result;
  }

  async convertTimezone(timeString, fromTz, toTz) {
    const response = await axios.post(
      `${this.gatewayUrl}/tools/call`,
      {
        tool: 'convert_timezone',
        arguments: {
          time_string: timeString,
          from_timezone: fromTz,
          to_timezone: toTz
        }
      },
      { headers: this.headers }
    );
    return response.data.result;
  }
}

// Usage
const client = new TimeClient();
client.getCurrentTime('America/New_York', 'readable')
  .then(result => console.log(result.time));
```

### Shell Script Integration

```bash
#!/bin/bash

# World Clock Script
# Shows current time in multiple timezones

TIMEZONES=("UTC" "America/New_York" "Europe/London" "Asia/Tokyo" "Australia/Sydney")

echo "World Clock - $(date)"
echo "================================"

for tz in "${TIMEZONES[@]}"; do
  result=$(curl -s -X POST \
    -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
      \"tool\": \"get_current_time\",
      \"arguments\": {
        \"format\": \"readable\",
        \"timezone\": \"$tz\"
      }
    }" \
    $GATEWAY_URL/tools/call)
  
  time=$(echo "$result" | jq -r '.result.time')
  printf "%-20s: %s\n" "$tz" "$time"
done
```

## Testing and Debugging

### Test All Tools

```bash
#!/bin/bash

echo "Testing all tools..."

# Test 1: get_current_time
echo "1. Testing get_current_time..."
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tool":"get_current_time","arguments":{"format":"iso"}}' \
  $GATEWAY_URL/tools/call | jq

# Test 2: convert_timezone
echo "2. Testing convert_timezone..."
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tool":"convert_timezone","arguments":{"time_string":"2024-01-15T10:00:00","from_timezone":"UTC","to_timezone":"America/New_York"}}' \
  $GATEWAY_URL/tools/call | jq

# Test 3: calculate_time_diff
echo "3. Testing calculate_time_diff..."
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tool":"calculate_time_diff","arguments":{"start_time":"2024-01-15T10:00:00Z","end_time":"2024-01-15T15:00:00Z","unit":"hours"}}' \
  $GATEWAY_URL/tools/call | jq

# Test 4: list_timezones
echo "4. Testing list_timezones..."
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tool":"list_timezones","arguments":{"region":"America"}}' \
  $GATEWAY_URL/tools/call | jq

# Test 5: add_time
echo "5. Testing add_time..."
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tool":"add_time","arguments":{"base_time":"now","days":1,"hours":2}}' \
  $GATEWAY_URL/tools/call | jq

echo "All tests complete!"
```

## Performance Tips

1. **Reuse Connections**: Keep HTTP connections alive for multiple requests
2. **Batch Requests**: Group related tool calls when possible
3. **Cache Results**: Cache timezone lists and other static data
4. **Use Appropriate Timeouts**: Set reasonable timeouts for API calls
5. **Monitor Token Expiration**: Refresh tokens before they expire

## Security Best Practices

1. **Never commit tokens**: Keep `.env` in `.gitignore`
2. **Use HTTPS in production**: Always use encrypted connections
3. **Rotate tokens regularly**: Generate new tokens periodically
4. **Limit token scope**: Use minimal permissions needed
5. **Monitor API usage**: Track and alert on unusual patterns

## Next Steps

- Explore the [Architecture Documentation](docs/architecture.md)
- Read the [Full README](README.md)
- Check out the [Quick Start Guide](QUICKSTART.md)
- Visit the [ContextForge GitHub](https://github.com/IBM/mcp-context-forge)