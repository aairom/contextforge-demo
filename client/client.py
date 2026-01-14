#!/usr/bin/env python3
"""
ContextForge MCP Gateway Client
Demonstrates how to interact with MCP servers through the ContextForge Gateway
"""

import os
import sys
import json
import requests
from typing import Dict, List, Any, Optional
from datetime import datetime


class ContextForgeClient:
    """Client for interacting with ContextForge MCP Gateway."""
    
    def __init__(self, gateway_url: str, bearer_token: str):
        """
        Initialize the client.
        
        Args:
            gateway_url: Base URL of the gateway (e.g., http://localhost:4444)
            bearer_token: Bearer token for authentication
        """
        self.gateway_url = gateway_url.rstrip('/')
        self.bearer_token = bearer_token
        self.headers = {
            'Authorization': f'Bearer {bearer_token}',
            'Content-Type': 'application/json'
        }
    
    def get_version(self) -> Dict[str, Any]:
        """Get gateway version information."""
        response = requests.get(
            f'{self.gateway_url}/version',
            headers=self.headers
        )
        response.raise_for_status()
        return response.json()
    
    def list_gateways(self) -> List[Dict[str, Any]]:
        """List all registered gateways."""
        response = requests.get(
            f'{self.gateway_url}/gateways',
            headers=self.headers
        )
        response.raise_for_status()
        return response.json()
    
    def list_servers(self) -> List[Dict[str, Any]]:
        """List all registered MCP servers."""
        response = requests.get(
            f'{self.gateway_url}/servers',
            headers=self.headers
        )
        response.raise_for_status()
        return response.json()
    
    def register_server(self, name: str, description: str, 
                       transport_type: str = "stdio",
                       command: str = None,
                       args: List[str] = None,
                       env: Dict[str, str] = None) -> Dict[str, Any]:
        """
        Register a new MCP server with the gateway.
        
        Args:
            name: Server name
            description: Server description
            transport_type: Transport type (stdio, sse, etc.)
            command: Command to run the server
            args: Command arguments
            env: Environment variables
        """
        payload = {
            "server": {
                "name": name,
                "description": description
            }
        }
        
        if transport_type:
            payload["server"]["transport_type"] = transport_type
        if command:
            payload["server"]["command"] = command
        if args:
            payload["server"]["args"] = args
        if env:
            payload["server"]["env"] = env
        
        response = requests.post(
            f'{self.gateway_url}/servers',
            headers=self.headers,
            json=payload
        )
        response.raise_for_status()
        return response.json()
    
    def list_tools(self, server_name: Optional[str] = None) -> List[Dict[str, Any]]:
        """
        List all available tools.
        
        Args:
            server_name: Optional server name to filter tools
        """
        url = f'{self.gateway_url}/tools'
        if server_name:
            url += f'?server={server_name}'
        
        response = requests.get(url, headers=self.headers)
        response.raise_for_status()
        return response.json()
    
    def call_tool(self, tool_name: str, arguments: Dict[str, Any]) -> Dict[str, Any]:
        """
        Call a tool through the gateway.
        
        Args:
            tool_name: Name of the tool to call
            arguments: Tool arguments
        """
        payload = {
            "tool": tool_name,
            "arguments": arguments
        }
        
        response = requests.post(
            f'{self.gateway_url}/tools/call',
            headers=self.headers,
            json=payload
        )
        response.raise_for_status()
        return response.json()


def print_section(title: str):
    """Print a section header."""
    print(f"\n{'='*60}")
    print(f"  {title}")
    print(f"{'='*60}\n")


def print_json(data: Any, indent: int = 2):
    """Pretty print JSON data."""
    print(json.dumps(data, indent=indent))


def demo_basic_operations(client: ContextForgeClient):
    """Demonstrate basic gateway operations."""
    
    print_section("1. Gateway Version")
    try:
        version = client.get_version()
        print_json(version)
    except Exception as e:
        print(f"Error: {e}")
    
    print_section("2. List Gateways")
    try:
        gateways = client.list_gateways()
        print_json(gateways)
    except Exception as e:
        print(f"Error: {e}")
    
    print_section("3. List Registered Servers")
    try:
        servers = client.list_servers()
        print(f"Found {len(servers)} server(s)")
        print_json(servers)
    except Exception as e:
        print(f"Error: {e}")


def demo_server_registration(client: ContextForgeClient):
    """Demonstrate server registration."""
    
    print_section("4. Register Time Server")
    try:
        # Register the time server
        result = client.register_server(
            name="time_server",
            description="Time and timezone tools for MCP",
            transport_type="stdio",
            command="python3",
            args=["-m", "mcp-server.server"],
            env={}
        )
        print("Server registered successfully!")
        print_json(result)
    except Exception as e:
        print(f"Note: Server may already be registered. Error: {e}")


def demo_tool_operations(client: ContextForgeClient):
    """Demonstrate tool listing and calling."""
    
    print_section("5. List Available Tools")
    try:
        tools = client.list_tools()
        print(f"Found {len(tools)} tool(s)")
        for tool in tools:
            print(f"\n  - {tool.get('name', 'unknown')}: {tool.get('description', 'No description')}")
    except Exception as e:
        print(f"Error: {e}")
        return
    
    print_section("6. Call Tool: get_current_time")
    try:
        result = client.call_tool(
            "get_current_time",
            {
                "format": "readable",
                "timezone": "UTC"
            }
        )
        print("Result:")
        print_json(result)
    except Exception as e:
        print(f"Error: {e}")
    
    print_section("7. Call Tool: convert_timezone")
    try:
        current_time = datetime.utcnow().isoformat()
        result = client.call_tool(
            "convert_timezone",
            {
                "time_string": current_time,
                "from_timezone": "UTC",
                "to_timezone": "America/New_York"
            }
        )
        print("Result:")
        print_json(result)
    except Exception as e:
        print(f"Error: {e}")
    
    print_section("8. Call Tool: list_timezones")
    try:
        result = client.call_tool(
            "list_timezones",
            {
                "region": "America"
            }
        )
        print("Result:")
        print_json(result)
    except Exception as e:
        print(f"Error: {e}")
    
    print_section("9. Call Tool: add_time")
    try:
        result = client.call_tool(
            "add_time",
            {
                "base_time": "now",
                "days": 7,
                "hours": 3,
                "minutes": 30
            }
        )
        print("Result:")
        print_json(result)
    except Exception as e:
        print(f"Error: {e}")


def interactive_mode(client: ContextForgeClient):
    """Run in interactive mode."""
    
    print_section("Interactive Mode")
    print("Available commands:")
    print("  1. list-tools    - List all available tools")
    print("  2. call-tool     - Call a specific tool")
    print("  3. list-servers  - List registered servers")
    print("  4. version       - Show gateway version")
    print("  5. quit          - Exit interactive mode")
    
    while True:
        print("\n" + "-"*60)
        command = input("\nEnter command (1-5): ").strip()
        
        if command == "1" or command.lower() == "list-tools":
            try:
                tools = client.list_tools()
                print(f"\nFound {len(tools)} tool(s):")
                for i, tool in enumerate(tools, 1):
                    print(f"{i}. {tool.get('name', 'unknown')}")
                    print(f"   {tool.get('description', 'No description')}")
            except Exception as e:
                print(f"Error: {e}")
        
        elif command == "2" or command.lower() == "call-tool":
            tool_name = input("Enter tool name: ").strip()
            print("Enter arguments as JSON (or press Enter for empty):")
            args_str = input().strip()
            
            try:
                arguments = json.loads(args_str) if args_str else {}
                result = client.call_tool(tool_name, arguments)
                print("\nResult:")
                print_json(result)
            except json.JSONDecodeError:
                print("Error: Invalid JSON format")
            except Exception as e:
                print(f"Error: {e}")
        
        elif command == "3" or command.lower() == "list-servers":
            try:
                servers = client.list_servers()
                print(f"\nFound {len(servers)} server(s):")
                print_json(servers)
            except Exception as e:
                print(f"Error: {e}")
        
        elif command == "4" or command.lower() == "version":
            try:
                version = client.get_version()
                print("\nGateway Version:")
                print_json(version)
            except Exception as e:
                print(f"Error: {e}")
        
        elif command == "5" or command.lower() == "quit":
            print("\nExiting interactive mode...")
            break
        
        else:
            print("Invalid command. Please enter 1-5.")


def main():
    """Main entry point."""
    
    # Get configuration from environment
    gateway_url = os.getenv('GATEWAY_URL', 'http://localhost:4444')
    bearer_token = os.getenv('MCPGATEWAY_BEARER_TOKEN')
    
    if not bearer_token:
        print("Error: MCPGATEWAY_BEARER_TOKEN environment variable not set")
        print("\nTo generate a token, run:")
        print("  export MCPGATEWAY_BEARER_TOKEN=$(python3 -m mcpgateway.utils.create_jwt_token \\")
        print("    --username admin@example.com --exp 10000 --secret my-test-key)")
        sys.exit(1)
    
    print("="*60)
    print("  ContextForge MCP Gateway Client Demo")
    print("="*60)
    print(f"\nGateway URL: {gateway_url}")
    print(f"Token: {bearer_token[:20]}...")
    
    # Initialize client
    client = ContextForgeClient(gateway_url, bearer_token)
    
    # Check if running in demo mode or interactive mode
    mode = os.getenv('CLIENT_MODE', 'demo')
    
    if mode == 'interactive':
        interactive_mode(client)
    else:
        # Run demo
        demo_basic_operations(client)
        demo_server_registration(client)
        demo_tool_operations(client)
        
        print_section("Demo Complete!")
        print("To run in interactive mode, set CLIENT_MODE=interactive")
        print("\nExample:")
        print("  export CLIENT_MODE=interactive")
        print("  python client.py")


if __name__ == "__main__":
    main()

# Made with Bob
