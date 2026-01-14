#!/usr/bin/env python3
"""
Simple MCP Time Server
Provides tools for time operations, timezone conversions, and time calculations.
"""

import asyncio
import json
from datetime import datetime, timezone, timedelta
from typing import Any, Dict, List
import pytz

from mcp.server import Server
from mcp.server.stdio import stdio_server
from mcp.types import (
    Tool,
    TextContent,
    ImageContent,
    EmbeddedResource,
)


# Initialize the MCP server
app = Server("time-server")


@app.list_tools()
async def list_tools() -> List[Tool]:
    """List available tools."""
    return [
        Tool(
            name="get_current_time",
            description="Get the current time in various formats and timezones",
            inputSchema={
                "type": "object",
                "properties": {
                    "format": {
                        "type": "string",
                        "description": "Output format: 'iso', 'unix', 'readable', or 'custom'",
                        "enum": ["iso", "unix", "readable", "custom"],
                        "default": "iso"
                    },
                    "timezone": {
                        "type": "string",
                        "description": "Timezone name (e.g., 'UTC', 'America/New_York', 'Europe/London')",
                        "default": "UTC"
                    },
                    "custom_format": {
                        "type": "string",
                        "description": "Custom strftime format string (only used when format='custom')",
                        "default": "%Y-%m-%d %H:%M:%S"
                    }
                },
                "required": []
            }
        ),
        Tool(
            name="convert_timezone",
            description="Convert a time from one timezone to another",
            inputSchema={
                "type": "object",
                "properties": {
                    "time_string": {
                        "type": "string",
                        "description": "Time string in ISO format (e.g., '2024-01-15T10:30:00')"
                    },
                    "from_timezone": {
                        "type": "string",
                        "description": "Source timezone (e.g., 'UTC', 'America/New_York')",
                        "default": "UTC"
                    },
                    "to_timezone": {
                        "type": "string",
                        "description": "Target timezone (e.g., 'Europe/Paris', 'Asia/Tokyo')"
                    }
                },
                "required": ["time_string", "to_timezone"]
            }
        ),
        Tool(
            name="calculate_time_diff",
            description="Calculate the difference between two times",
            inputSchema={
                "type": "object",
                "properties": {
                    "start_time": {
                        "type": "string",
                        "description": "Start time in ISO format"
                    },
                    "end_time": {
                        "type": "string",
                        "description": "End time in ISO format"
                    },
                    "unit": {
                        "type": "string",
                        "description": "Unit for the result: 'seconds', 'minutes', 'hours', 'days'",
                        "enum": ["seconds", "minutes", "hours", "days"],
                        "default": "hours"
                    }
                },
                "required": ["start_time", "end_time"]
            }
        ),
        Tool(
            name="list_timezones",
            description="List all available timezone names, optionally filtered by region",
            inputSchema={
                "type": "object",
                "properties": {
                    "region": {
                        "type": "string",
                        "description": "Filter by region (e.g., 'America', 'Europe', 'Asia')",
                        "default": ""
                    }
                },
                "required": []
            }
        ),
        Tool(
            name="add_time",
            description="Add a duration to a given time",
            inputSchema={
                "type": "object",
                "properties": {
                    "base_time": {
                        "type": "string",
                        "description": "Base time in ISO format (or 'now' for current time)"
                    },
                    "days": {
                        "type": "integer",
                        "description": "Number of days to add",
                        "default": 0
                    },
                    "hours": {
                        "type": "integer",
                        "description": "Number of hours to add",
                        "default": 0
                    },
                    "minutes": {
                        "type": "integer",
                        "description": "Number of minutes to add",
                        "default": 0
                    },
                    "seconds": {
                        "type": "integer",
                        "description": "Number of seconds to add",
                        "default": 0
                    }
                },
                "required": ["base_time"]
            }
        )
    ]


@app.call_tool()
async def call_tool(name: str, arguments: Dict[str, Any]) -> List[TextContent]:
    """Handle tool calls."""
    
    try:
        if name == "get_current_time":
            return await get_current_time(arguments)
        elif name == "convert_timezone":
            return await convert_timezone(arguments)
        elif name == "calculate_time_diff":
            return await calculate_time_diff(arguments)
        elif name == "list_timezones":
            return await list_timezones(arguments)
        elif name == "add_time":
            return await add_time(arguments)
        else:
            return [TextContent(
                type="text",
                text=f"Unknown tool: {name}"
            )]
    except Exception as e:
        return [TextContent(
            type="text",
            text=f"Error executing tool '{name}': {str(e)}"
        )]


async def get_current_time(arguments: Dict[str, Any]) -> List[TextContent]:
    """Get current time in specified format and timezone."""
    format_type = arguments.get("format", "iso")
    tz_name = arguments.get("timezone", "UTC")
    custom_format = arguments.get("custom_format", "%Y-%m-%d %H:%M:%S")
    
    try:
        tz = pytz.timezone(tz_name)
        now = datetime.now(tz)
        
        if format_type == "iso":
            result = now.isoformat()
        elif format_type == "unix":
            result = str(int(now.timestamp()))
        elif format_type == "readable":
            result = now.strftime("%A, %B %d, %Y at %I:%M:%S %p %Z")
        elif format_type == "custom":
            result = now.strftime(custom_format)
        else:
            result = now.isoformat()
        
        return [TextContent(
            type="text",
            text=json.dumps({
                "time": result,
                "timezone": tz_name,
                "format": format_type,
                "utc_offset": now.strftime("%z")
            }, indent=2)
        )]
    except Exception as e:
        return [TextContent(
            type="text",
            text=f"Error: {str(e)}"
        )]


async def convert_timezone(arguments: Dict[str, Any]) -> List[TextContent]:
    """Convert time between timezones."""
    time_string = arguments.get("time_string")
    from_tz_name = arguments.get("from_timezone", "UTC")
    to_tz_name = arguments.get("to_timezone")
    
    try:
        from_tz = pytz.timezone(from_tz_name)
        to_tz = pytz.timezone(to_tz_name)
        
        # Parse the time string
        dt = datetime.fromisoformat(time_string.replace('Z', '+00:00'))
        
        # If naive, localize to from_timezone
        if dt.tzinfo is None:
            dt = from_tz.localize(dt)
        
        # Convert to target timezone
        converted = dt.astimezone(to_tz)
        
        return [TextContent(
            type="text",
            text=json.dumps({
                "original_time": time_string,
                "original_timezone": from_tz_name,
                "converted_time": converted.isoformat(),
                "target_timezone": to_tz_name,
                "readable": converted.strftime("%A, %B %d, %Y at %I:%M:%S %p %Z")
            }, indent=2)
        )]
    except Exception as e:
        return [TextContent(
            type="text",
            text=f"Error: {str(e)}"
        )]


async def calculate_time_diff(arguments: Dict[str, Any]) -> List[TextContent]:
    """Calculate difference between two times."""
    start_time = arguments.get("start_time")
    end_time = arguments.get("end_time")
    unit = arguments.get("unit", "hours")
    
    try:
        start_dt = datetime.fromisoformat(start_time.replace('Z', '+00:00'))
        end_dt = datetime.fromisoformat(end_time.replace('Z', '+00:00'))
        
        diff = end_dt - start_dt
        total_seconds = diff.total_seconds()
        
        if unit == "seconds":
            result = total_seconds
        elif unit == "minutes":
            result = total_seconds / 60
        elif unit == "hours":
            result = total_seconds / 3600
        elif unit == "days":
            result = total_seconds / 86400
        else:
            result = total_seconds
        
        return [TextContent(
            type="text",
            text=json.dumps({
                "start_time": start_time,
                "end_time": end_time,
                "difference": result,
                "unit": unit,
                "human_readable": str(diff)
            }, indent=2)
        )]
    except Exception as e:
        return [TextContent(
            type="text",
            text=f"Error: {str(e)}"
        )]


async def list_timezones(arguments: Dict[str, Any]) -> List[TextContent]:
    """List available timezones."""
    region = arguments.get("region", "")
    
    try:
        all_timezones = pytz.all_timezones
        
        if region:
            filtered = [tz for tz in all_timezones if tz.startswith(region)]
        else:
            filtered = list(all_timezones)
        
        return [TextContent(
            type="text",
            text=json.dumps({
                "total_count": len(filtered),
                "region_filter": region if region else "none",
                "timezones": filtered[:50],  # Limit to first 50
                "note": "Showing first 50 results" if len(filtered) > 50 else "All results shown"
            }, indent=2)
        )]
    except Exception as e:
        return [TextContent(
            type="text",
            text=f"Error: {str(e)}"
        )]


async def add_time(arguments: Dict[str, Any]) -> List[TextContent]:
    """Add duration to a time."""
    base_time = arguments.get("base_time")
    days = arguments.get("days", 0)
    hours = arguments.get("hours", 0)
    minutes = arguments.get("minutes", 0)
    seconds = arguments.get("seconds", 0)
    
    try:
        if base_time.lower() == "now":
            dt = datetime.now(timezone.utc)
        else:
            dt = datetime.fromisoformat(base_time.replace('Z', '+00:00'))
        
        delta = timedelta(days=days, hours=hours, minutes=minutes, seconds=seconds)
        result_dt = dt + delta
        
        return [TextContent(
            type="text",
            text=json.dumps({
                "base_time": dt.isoformat(),
                "added_duration": {
                    "days": days,
                    "hours": hours,
                    "minutes": minutes,
                    "seconds": seconds
                },
                "result_time": result_dt.isoformat(),
                "human_readable": result_dt.strftime("%A, %B %d, %Y at %I:%M:%S %p %Z")
            }, indent=2)
        )]
    except Exception as e:
        return [TextContent(
            type="text",
            text=f"Error: {str(e)}"
        )]


async def main():
    """Run the MCP server."""
    async with stdio_server() as (read_stream, write_stream):
        await app.run(
            read_stream,
            write_stream,
            app.create_initialization_options()
        )


if __name__ == "__main__":
    print("Starting Time MCP Server...", flush=True)
    asyncio.run(main())

# Made with Bob
