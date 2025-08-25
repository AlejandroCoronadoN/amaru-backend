# MindLogger Backend API Documentation

## Overview
The **MindLogger Backend API** is a FastAPI-based Python application that serves as the central backend service for the MindLogger ecosystem. It provides RESTful APIs for applet management, user authentication, data collection, and system administration while maintaining high performance, security, and scalability.

## System Architecture

### Core Technologies
- **Framework**: FastAPI 0.116 with Python 3.13
- **Database**: PostgreSQL 14+ with SQLAlchemy 1.4 (async)
- **Caching**: Redis 5.2
- **Message Queue**: RabbitMQ with aio-pika
- **Task Queue**: TaskIQ with Redis backend
- **Authentication**: JWT with PyJWT 2.10
- **Validation**: Pydantic 1.10 with email validation
- **Testing**: pytest with async support
- **Code Quality**: Ruff, mypy, pre-commit hooks
- **Monitoring**: DataDog, Sentry SDK
- **Containerization**: Docker with docker-compose

### Project Structure

```
src/
├── apps/                       # Application modules
│   ├── activities/            # Activity management
│   ├── applets/               # Applet CRUD operations
│   ├── authentication/       # User auth & JWT handling
│   ├── answers/               # Response data management
│   ├── users/                 # User management
│   ├── workspaces/            # Multi-tenant workspaces
│   ├── alerts/                # System alerts & notifications
│   ├── integrations/          # External service integrations
│   └── shared/                # Shared utilities & domain objects
├── config/                     # Application configuration
├── infrastructure/            # Core infrastructure
│   ├── database/              # Database models & migrations
│   ├── storage/               # File storage abstraction
│   ├── cache/                 # Redis caching layer
│   └── http/                  # HTTP utilities & middleware
├── middlewares/               # Custom middleware
└── main.py                    # Application entry point
```

## Core Application Modules

### 1. Authentication (`apps/authentication/`)
**Purpose**: Comprehensive user authentication and authorization system.

**Key Features**:
- **JWT Authentication**: Access and refresh token management
- **Password Security**: bcrypt hashing with salt
- **Multi-Factor Auth**: Support for additional security layers
- **Token Rotation**: Secure refresh token handling
- **Session Management**: User session tracking

**API Endpoints**:
- `POST /auth/login` - User authentication
- `POST /auth/token/refresh` - Token refresh
- `POST /auth/logout` - Session termination
- `POST /auth/password/recover` - Password recovery
- `POST /auth/password/reset` - Password reset

### 2. Applets (`apps/applets/`)
**Purpose**: Central applet management system for assessment creation and distribution.

**Key Features**:
- **Applet CRUD**: Create, read, update, delete applets
- **Version Control**: Complete applet versioning system
- **Publishing**: Applet publication and distribution
- **Encryption**: End-to-end encryption for sensitive applets
- **Duplication**: Clone applets with modifications
- **Data Retention**: Configurable data retention policies

**API Endpoints**:
- `GET /applets` - List user applets
- `POST /applets` - Create new applet
- `GET /applets/{id}` - Retrieve applet details
- `PUT /applets/{id}` - Update applet
- `POST /applets/{id}/duplicate` - Duplicate applet
- `POST /applets/{id}/publish` - Publish applet version

### 3. Activities (`apps/activities/`)
**Purpose**: Individual assessment activity management within applets.

**Key Features**:
- **Activity Builder**: Create complex assessment activities
- **Item Management**: Question and response type handling
- **Flow Control**: Conditional logic and branching
- **Reusable Components**: Shared item choices and templates
- **Metadata Management**: Activity configuration and settings

**Supported Item Types**:
- Text input (short and long form)
- Single/multiple choice questions
- Slider and numeric inputs
- Date/time pickers
- Audio/video recording
- Photo capture
- Drawing/sketching
- Geolocation capture
- Performance tasks (Flanker, A-B Trails)

### 4. Answers (`apps/answers/`)
**Purpose**: Response data collection, storage, and management.

**Key Features**:
- **Data Collection**: Secure response storage
- **Encryption**: End-to-end encrypted responses
- **Validation**: Response data validation and integrity
- **Export**: Data export in multiple formats
- **Analytics**: Response analysis and reporting
- **Streaming**: Real-time data streaming support

**API Endpoints**:
- `POST /answers` - Submit activity responses
- `GET /answers` - Retrieve response data
- `GET /answers/export` - Export response data
- `GET /answers/analytics` - Response analytics

### 5. Users (`apps/users/`)
**Purpose**: User account management and profile handling.

**Key Features**:
- **User Registration**: Account creation and verification
- **Profile Management**: User profile updates
- **Role Management**: Role-based access control
- **Workspace Access**: Multi-tenant user access
- **Account Recovery**: Password and account recovery

**User Roles**:
- **Super Admin**: System-wide administration
- **Owner**: Workspace ownership and management
- **Manager**: Applet and user management
- **Coordinator**: Participant coordination
- **Editor**: Applet editing permissions
- **Reviewer**: Data review and analysis
- **Respondent**: Assessment participation

### 6. Workspaces (`apps/workspaces/`)
**Purpose**: Multi-tenant workspace management system.

**Key Features**:
- **Tenant Isolation**: Secure data separation
- **Workspace Creation**: New workspace provisioning
- **Access Control**: Workspace-level permissions
- **Resource Management**: Storage and database allocation
- **Billing Integration**: Usage tracking and billing

### 7. Integrations (`apps/integrations/`)
**Purpose**: External service integrations and third-party APIs.

**Supported Integrations**:
- **Loris**: IIIF image server integration
- **OneUpHealth**: Healthcare data integration
- **Prolific**: Research participant recruitment
- **Firebase**: Push notification services
- **AWS S3**: File storage services
- **Azure Blob**: Alternative file storage

### 8. Alerts (`apps/alerts/`)
**Purpose**: System alerts and real-time notifications.

**Key Features**:
- **Real-time Alerts**: WebSocket-based notifications
- **Alert Management**: Create, update, dismiss alerts
- **Notification Routing**: User-specific alert delivery
- **Alert History**: Historical alert tracking

## Infrastructure Layer

### Database (`infrastructure/database/`)
**Architecture**: PostgreSQL with SQLAlchemy ORM and Alembic migrations.

**Key Models**:
- **Users**: User accounts and authentication
- **Applets**: Assessment applet definitions
- **Activities**: Individual assessment activities
- **Activity Items**: Question/response components
- **Answers**: Response data storage
- **User Applet Access**: Permission management
- **Workspaces**: Multi-tenant data isolation

**Features**:
- **Async Operations**: Fully asynchronous database operations
- **Connection Pooling**: Optimized connection management
- **Migrations**: Automated database schema management
- **Soft Deletes**: Data retention with soft delete patterns
- **Audit Trail**: Complete change tracking

### Storage (`infrastructure/storage/`)
**Purpose**: Abstracted file storage system supporting multiple backends.

**Supported Backends**:
- **AWS S3**: Primary cloud storage
- **Azure Blob Storage**: Alternative cloud storage
- **Google Cloud Storage**: Additional cloud option
- **Local Storage**: Development and testing

**Features**:
- **Encryption**: File encryption at rest
- **Access Control**: Signed URL generation
- **Compression**: Automatic file compression
- **CDN Integration**: Content delivery optimization

### Caching (`infrastructure/cache/`)
**Purpose**: Redis-based caching layer for performance optimization.

**Cache Strategies**:
- **Query Caching**: Database query result caching
- **Session Storage**: User session management
- **Rate Limiting**: API rate limiting implementation
- **Temporary Data**: Short-lived data storage

### Task Queue (`infrastructure/tasks/`)
**Purpose**: Asynchronous task processing with TaskIQ.

**Task Types**:
- **Email Sending**: Asynchronous email delivery
- **Data Export**: Large dataset export processing
- **File Processing**: Media file processing
- **Cleanup Jobs**: Maintenance and cleanup tasks
- **Report Generation**: Automated report creation

## Security & Compliance

### Authentication & Authorization
- **JWT Tokens**: Stateless authentication with refresh tokens
- **Role-Based Access**: Granular permission system
- **Multi-Factor Auth**: Additional security layers
- **Session Management**: Secure session handling
- **API Key Support**: Service-to-service authentication

### Data Protection
- **End-to-End Encryption**: AES-256 encryption for sensitive data
- **Database Encryption**: Encrypted database fields
- **TLS/SSL**: Encrypted data transmission
- **Key Management**: Secure cryptographic key handling
- **Data Anonymization**: Privacy-preserving data processing

### Compliance
- **HIPAA Compliance**: Healthcare data protection
- **GDPR Support**: European privacy regulation compliance
- **Audit Logging**: Comprehensive activity tracking
- **Data Retention**: Configurable retention policies
- **Access Controls**: Fine-grained permission management

## API Design & Documentation

### RESTful Architecture
- **Resource-Based URLs**: Intuitive API endpoints
- **HTTP Methods**: Proper verb usage (GET, POST, PUT, DELETE)
- **Status Codes**: Appropriate HTTP status responses
- **Pagination**: Efficient large dataset handling
- **Filtering**: Advanced query filtering options

### OpenAPI Specification
- **Interactive Docs**: Swagger UI at `/docs`
- **API Schema**: Complete OpenAPI 3.0 specification
- **Request/Response Models**: Pydantic model validation
- **Authentication**: JWT bearer token support
- **Error Responses**: Standardized error formats

### Versioning Strategy
- **URL Versioning**: Version-specific endpoints
- **Backward Compatibility**: Maintained compatibility
- **Deprecation Policy**: Graceful feature deprecation
- **Migration Guides**: Version upgrade documentation

## Performance & Scalability

### Database Optimization
- **Query Optimization**: Efficient database queries
- **Indexing Strategy**: Optimized database indexes
- **Connection Pooling**: Managed database connections
- **Read Replicas**: Scalable read operations
- **Partitioning**: Large table partitioning

### Caching Strategy
- **Multi-Level Caching**: Application and database caching
- **Cache Invalidation**: Smart cache invalidation
- **CDN Integration**: Static asset delivery
- **Query Optimization**: Cached query results

### Horizontal Scaling
- **Stateless Design**: Horizontally scalable architecture
- **Load Balancing**: Multi-instance deployment
- **Microservice Ready**: Modular service architecture
- **Container Support**: Docker containerization

## Development & Operations

### Development Workflow
- **Environment Setup**: Docker-based development
- **Code Quality**: Automated linting and formatting
- **Testing**: Comprehensive test suite
- **Documentation**: Inline and external documentation

### CI/CD Pipeline
- **Automated Testing**: Test execution on commits
- **Code Quality Checks**: Linting and type checking
- **Security Scanning**: Vulnerability detection
- **Automated Deployment**: Production deployment pipeline

### Monitoring & Observability
- **Application Metrics**: Performance monitoring
- **Error Tracking**: Sentry integration
- **Logging**: Structured logging with correlation IDs
- **Health Checks**: Service health monitoring

---

## Architecture Diagram

```mermaid
graph TB
    subgraph "MindLogger Backend API"
        A[FastAPI Application] --> B[Authentication Layer]
        A --> C[API Router]
        
        subgraph "Core Applications"
            D[Applets Service]
            E[Activities Service]
            F[Users Service]
            G[Answers Service]
            H[Workspaces Service]
            I[Alerts Service]
        end
        
        subgraph "Infrastructure Layer"
            J[Database Layer]
            K[Storage Layer]
            L[Cache Layer]
            M[Task Queue]
        end
        
        subgraph "External Integrations"
            N[OneUpHealth]
            O[Loris IIIF]
            P[Prolific]
            Q[Firebase]
        end
        
        C --> D
        C --> E
        C --> F
        C --> G
        C --> H
        C --> I
        
        D --> J
        E --> J
        F --> J
        G --> J
        H --> J
        
        D --> K
        G --> K
        
        D --> L
        E --> L
        F --> L
        
        G --> M
        F --> M
        
        I --> N
        D --> O
        F --> P
        I --> Q
    end
    
    subgraph "Data Stores"
        R[(PostgreSQL)]
        S[(Redis)]
        T[File Storage]
        U[Message Queue]
    end
    
    J --> R
    L --> S
    K --> T
    M --> U
    
    subgraph "Client Applications"
        V[Admin Panel]
        W[Mobile App]
        X[Web App]
        Y[Report Server]
    end
    
    A --> V
    A --> W
    A --> X
    A --> Y
    
    style A fill:#e1f5fe
    style D fill:#f3e5f5
    style J fill:#e8f5e8
    style R fill:#fff3e0
```

This backend API serves as the robust foundation for the entire MindLogger ecosystem, providing secure, scalable, and feature-rich services for assessment creation, data collection, and system management while maintaining the highest standards of security and compliance.
