# ContextForge MCP Gateway - Architecture Diagrams

This document contains Mermaid diagrams illustrating the architecture and data flow of the ContextForge MCP Gateway demo application.

## Table of Contents

1. [System Overview](#system-overview)
2. [Component Architecture](#component-architecture)
3. [Data Flow - Tool Execution](#data-flow---tool-execution)
4. [Server Registration Flow](#server-registration-flow)
5. [Authentication Flow](#authentication-flow)
6. [Deployment Architecture](#deployment-architecture)

---

## System Overview

High-level view of the complete system:

```mermaid
graph TB
    subgraph "Client Layer"
        CLI[Python Client<br/>client.py]
        Browser[Web Browser<br/>Admin UI]
        API[External Apps<br/>via REST API]
    end
    
    subgraph "Gateway Layer"
        GW[ContextForge Gateway<br/>Port 4444]
        Auth[Authentication<br/>Bearer Token]
        Registry[Server Registry]
        ToolCatalog[Tool Catalog]
    end
    
    subgraph "Server Layer"
        MCP[MCP Time Server<br/>Port 8003]
        Tools[Time Tools<br/>5 operations]
    end
    
    CLI -->|HTTP/REST| GW
    Browser -->|HTTP| GW
    API -->|HTTP/REST| GW
    
    GW -->|Authenticate| Auth
    GW -->|Lookup| Registry
    GW -->|Query| ToolCatalog
    GW -->|MCP Protocol| MCP
    
    MCP -->|Execute| Tools
    
    style GW fill:#4CAF50
    style MCP fill:#2196F3
    style CLI fill:#FF9800
```

---

## Component Architecture

Detailed component structure:

```mermaid
graph TB
    subgraph "Client Application"
        ClientMain[Main Entry Point]
        ClientAPI[ContextForgeClient Class]
        ClientAuth[Token Management]
        ClientDemo[Demo Mode]
        ClientInteractive[Interactive Mode]
        
        ClientMain --> ClientAPI
        ClientMain --> ClientAuth
        ClientMain --> ClientDemo
        ClientMain --> ClientInteractive
        ClientAPI --> ClientAuth
    end
    
    subgraph "ContextForge Gateway"
        GatewayAPI[REST API Server<br/>FastAPI]
        GatewayAuth[Auth Middleware<br/>JWT Validation]
        GatewayRegistry[Server Registry<br/>Virtual Servers]
        GatewayTools[Tool Service<br/>Catalog & Execution]
        GatewayTransport[Transport Layer<br/>MCP Protocol]
        GatewayAdmin[Admin UI<br/>Web Interface]
        
        GatewayAPI --> GatewayAuth
        GatewayAPI --> GatewayRegistry
        GatewayAPI --> GatewayTools
        GatewayAPI --> GatewayAdmin
        GatewayTools --> GatewayTransport
    end
    
    subgraph "MCP Time Server"
        ServerMain[Server Main<br/>server.py]
        ServerTools[Tool Handlers<br/>5 implementations]
        ServerMCP[MCP Framework<br/>stdio transport]
        ServerLib[Libraries<br/>pytz, datetime]
        
        ServerMain --> ServerTools
        ServerMain --> ServerMCP
        ServerTools --> ServerLib
    end
    
    ClientAPI -->|HTTPS| GatewayAPI
    GatewayTransport -->|stdio/SSE| ServerMCP
    
    style GatewayAPI fill:#4CAF50
    style ServerMain fill:#2196F3
    style ClientAPI fill:#FF9800
```

---

## Data Flow - Tool Execution

Complete flow from client request to response:

```mermaid
sequenceDiagram
    participant Client as Python Client
    participant Gateway as ContextForge Gateway
    participant Auth as Auth Service
    participant Registry as Server Registry
    participant Transport as MCP Transport
    participant Server as MCP Time Server
    
    Client->>Gateway: POST /tools/call<br/>{tool: "get_current_time", args: {...}}
    
    Gateway->>Auth: Validate Bearer Token
    Auth-->>Gateway: Token Valid ✓
    
    Gateway->>Registry: Lookup Tool "get_current_time"
    Registry-->>Gateway: Found in "time_server"
    
    Gateway->>Transport: Translate REST → MCP
    Note over Transport: Convert to MCP protocol format
    
    Transport->>Server: MCP Request (stdio)
    Note over Server: {<br/>  method: "tools/call",<br/>  params: {...}<br/>}
    
    Server->>Server: Execute get_current_time()
    Note over Server: Process timezone,<br/>format time,<br/>return result
    
    Server-->>Transport: MCP Response
    Note over Transport: {<br/>  result: {<br/>    time: "...",<br/>    timezone: "..."<br/>  }<br/>}
    
    Transport-->>Gateway: Translate MCP → REST
    Gateway-->>Client: HTTP 200 OK<br/>{result: {...}}
    
    Note over Client: Display result<br/>to user
```

---

## Server Registration Flow

How MCP servers are registered with the gateway:

```mermaid
sequenceDiagram
    participant Admin as Administrator
    participant Gateway as ContextForge Gateway
    participant Registry as Server Registry
    participant Server as MCP Server
    participant Catalog as Tool Catalog
    
    Admin->>Gateway: POST /servers<br/>{name, description, command, args}
    
    Gateway->>Gateway: Validate Request
    Note over Gateway: Check auth,<br/>validate config
    
    Gateway->>Registry: Create Virtual Server Entry
    Registry-->>Gateway: Server ID Generated
    
    Gateway->>Server: Start MCP Server Process
    Note over Server: Launch via stdio:<br/>python3 server.py
    
    Server-->>Gateway: Server Ready
    
    Gateway->>Server: Query Available Tools
    Server-->>Gateway: Tool List<br/>[get_current_time, convert_timezone, ...]
    
    Gateway->>Catalog: Register Tools
    Note over Catalog: Store tool metadata:<br/>- name<br/>- description<br/>- schema<br/>- server_id
    
    Catalog-->>Gateway: Tools Registered
    
    Gateway-->>Admin: HTTP 201 Created<br/>{server_id, status: "active"}
    
    Note over Admin: Server now available<br/>for tool calls
```

---

## Authentication Flow

JWT token generation and validation:

```mermaid
graph TB
    subgraph "Token Generation"
        Admin[Administrator]
        TokenGen[Token Generator<br/>create_jwt_token]
        JWT[JWT Token<br/>Signed with Secret]
        
        Admin -->|Request Token| TokenGen
        TokenGen -->|Generate| JWT
        JWT -->|Export| Admin
    end
    
    subgraph "Token Usage"
        Client[Client Application]
        Request[HTTP Request<br/>+ Bearer Token]
        Gateway[Gateway API]
        
        Client -->|Include Token| Request
        Request -->|Send| Gateway
    end
    
    subgraph "Token Validation"
        AuthMiddleware[Auth Middleware]
        Verify[Verify Signature]
        CheckExp[Check Expiration]
        ExtractClaims[Extract Claims]
        
        Gateway -->|Intercept| AuthMiddleware
        AuthMiddleware -->|Step 1| Verify
        Verify -->|Step 2| CheckExp
        CheckExp -->|Step 3| ExtractClaims
    end
    
    subgraph "Authorization"
        Allow[Allow Request]
        Deny[Deny Request<br/>401 Unauthorized]
        
        ExtractClaims -->|Valid| Allow
        ExtractClaims -->|Invalid| Deny
    end
    
    Allow -->|Process| Gateway
    
    style JWT fill:#4CAF50
    style Allow fill:#4CAF50
    style Deny fill:#f44336
```

---

## Deployment Architecture

Production deployment options:

```mermaid
graph TB
    subgraph "Load Balancer Layer"
        LB[Load Balancer<br/>AWS ALB / Nginx]
    end
    
    subgraph "Gateway Cluster"
        GW1[Gateway Instance 1<br/>Port 4444]
        GW2[Gateway Instance 2<br/>Port 4444]
        GW3[Gateway Instance 3<br/>Port 4444]
    end
    
    subgraph "Cache Layer"
        Redis[(Redis Cluster<br/>Session & Cache)]
    end
    
    subgraph "MCP Server Pool"
        MCP1[MCP Server 1<br/>Time Tools]
        MCP2[MCP Server 2<br/>Time Tools]
        MCP3[MCP Server 3<br/>Other Tools]
    end
    
    subgraph "Database Layer"
        DB[(PostgreSQL<br/>Server Registry)]
    end
    
    subgraph "Monitoring"
        Metrics[Prometheus<br/>Metrics]
        Logs[Grafana<br/>Dashboards]
    end
    
    Internet[Internet] -->|HTTPS| LB
    LB -->|Round Robin| GW1
    LB -->|Round Robin| GW2
    LB -->|Round Robin| GW3
    
    GW1 -->|Cache| Redis
    GW2 -->|Cache| Redis
    GW3 -->|Cache| Redis
    
    GW1 -->|Query| DB
    GW2 -->|Query| DB
    GW3 -->|Query| DB
    
    GW1 -->|MCP| MCP1
    GW1 -->|MCP| MCP2
    GW2 -->|MCP| MCP1
    GW2 -->|MCP| MCP3
    GW3 -->|MCP| MCP2
    GW3 -->|MCP| MCP3
    
    GW1 -->|Metrics| Metrics
    GW2 -->|Metrics| Metrics
    GW3 -->|Metrics| Metrics
    
    Metrics -->|Visualize| Logs
    
    style LB fill:#FF9800
    style Redis fill:#f44336
    style DB fill:#2196F3
    style Metrics fill:#9C27B0
```

---

## Tool Execution State Machine

State transitions during tool execution:

```mermaid
stateDiagram-v2
    [*] --> Idle: System Ready
    
    Idle --> Authenticating: Client Request
    Authenticating --> Authorized: Token Valid
    Authenticating --> Rejected: Token Invalid
    
    Authorized --> LookingUp: Find Tool
    LookingUp --> ToolFound: Tool Exists
    LookingUp --> NotFound: Tool Missing
    
    ToolFound --> Translating: Convert to MCP
    Translating --> Executing: Send to Server
    
    Executing --> Processing: Server Working
    Processing --> Success: Execution Complete
    Processing --> Error: Execution Failed
    
    Success --> Responding: Format Response
    Error --> Responding: Format Error
    
    Responding --> Idle: Return to Client
    
    Rejected --> [*]: 401 Unauthorized
    NotFound --> [*]: 404 Not Found
    
    note right of Authenticating
        Validate JWT token
        Check expiration
        Extract claims
    end note
    
    note right of Executing
        MCP protocol over stdio
        Async communication
        Timeout handling
    end note
```

---

## Network Communication Flow

Detailed network layer communication:

```mermaid
graph LR
    subgraph "Client Side"
        App[Application]
        HTTP[HTTP Client<br/>requests library]
    end
    
    subgraph "Network"
        Internet[Internet<br/>TCP/IP]
    end
    
    subgraph "Gateway Side"
        API[FastAPI Server<br/>Port 4444]
        Router[Request Router]
        Handler[Request Handler]
    end
    
    subgraph "MCP Communication"
        Translator[Protocol Translator]
        Stdio[stdio Transport]
    end
    
    subgraph "Server Side"
        MCPServer[MCP Server<br/>Port 8003]
        ToolHandler[Tool Handler]
    end
    
    App -->|JSON| HTTP
    HTTP -->|HTTPS<br/>REST API| Internet
    Internet -->|TCP 4444| API
    
    API -->|Route| Router
    Router -->|Dispatch| Handler
    Handler -->|Convert| Translator
    
    Translator -->|MCP JSON-RPC| Stdio
    Stdio -->|stdin/stdout| MCPServer
    
    MCPServer -->|Execute| ToolHandler
    ToolHandler -->|Result| MCPServer
    
    MCPServer -->|MCP Response| Stdio
    Stdio -->|Translate| Translator
    Translator -->|JSON| Handler
    Handler -->|HTTP Response| API
    
    API -->|HTTPS| Internet
    Internet -->|Response| HTTP
    HTTP -->|Parse| App
    
    style Internet fill:#FF9800
    style API fill:#4CAF50
    style MCPServer fill:#2196F3
```

---

## Error Handling Flow

How errors are handled throughout the system:

```mermaid
graph TD
    Start[Request Received] --> Auth{Authentication<br/>Valid?}
    
    Auth -->|No| AuthError[401 Unauthorized]
    Auth -->|Yes| FindTool{Tool<br/>Exists?}
    
    FindTool -->|No| NotFound[404 Not Found]
    FindTool -->|Yes| ValidateArgs{Arguments<br/>Valid?}
    
    ValidateArgs -->|No| BadRequest[400 Bad Request]
    ValidateArgs -->|Yes| Execute[Execute Tool]
    
    Execute --> ServerCheck{Server<br/>Responding?}
    
    ServerCheck -->|No| ServerError[503 Service Unavailable]
    ServerCheck -->|Yes| ToolExec{Tool<br/>Execution<br/>Success?}
    
    ToolExec -->|No| ToolError[500 Internal Server Error]
    ToolExec -->|Yes| Success[200 OK + Result]
    
    AuthError --> LogError[Log Error]
    NotFound --> LogError
    BadRequest --> LogError
    ServerError --> LogError
    ToolError --> LogError
    
    LogError --> ReturnError[Return Error Response]
    Success --> ReturnSuccess[Return Success Response]
    
    ReturnError --> End[End]
    ReturnSuccess --> End
    
    style Success fill:#4CAF50
    style AuthError fill:#f44336
    style NotFound fill:#f44336
    style BadRequest fill:#f44336
    style ServerError fill:#f44336
    style ToolError fill:#f44336
```

---

## Scaling Strategy

Horizontal scaling architecture:

```mermaid
graph TB
    subgraph "Auto-Scaling Group"
        direction TB
        GW1[Gateway 1]
        GW2[Gateway 2]
        GW3[Gateway 3]
        GWN[Gateway N]
    end
    
    subgraph "Shared State"
        Redis[(Redis<br/>Cache)]
        DB[(PostgreSQL<br/>Registry)]
    end
    
    subgraph "MCP Server Pool"
        direction TB
        MCP1[Server 1]
        MCP2[Server 2]
        MCP3[Server 3]
        MCPN[Server N]
    end
    
    LB[Load Balancer] --> GW1
    LB --> GW2
    LB --> GW3
    LB --> GWN
    
    GW1 -.->|Read/Write| Redis
    GW2 -.->|Read/Write| Redis
    GW3 -.->|Read/Write| Redis
    GWN -.->|Read/Write| Redis
    
    GW1 -.->|Query| DB
    GW2 -.->|Query| DB
    GW3 -.->|Query| DB
    GWN -.->|Query| DB
    
    GW1 -->|MCP| MCP1
    GW1 -->|MCP| MCP2
    GW2 -->|MCP| MCP2
    GW2 -->|MCP| MCP3
    GW3 -->|MCP| MCP1
    GW3 -->|MCP| MCPN
    GWN -->|MCP| MCP3
    GWN -->|MCP| MCPN
    
    style LB fill:#FF9800
    style Redis fill:#f44336
    style DB fill:#2196F3
```

---

## References

- [Main Architecture Documentation](architecture.md)
- [Project README](../README.md)
- [Mermaid Documentation](https://mermaid.js.org/)

---

**Note**: These diagrams can be rendered in any Markdown viewer that supports Mermaid, including GitHub, GitLab, and many documentation tools.