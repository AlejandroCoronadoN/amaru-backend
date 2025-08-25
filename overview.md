# MindLogger Backend - Project Overview

```mermaid
graph TB
    %% Color definitions for different areas
    classDef authColor fill:#FFE5CC,stroke:#FF8C00,stroke-width:2px,color:#000
    classDef databaseColor fill:#E5F3FF,stroke:#0066CC,stroke-width:2px,color:#000
    classDef apiColor fill:#E5FFE5,stroke:#00AA00,stroke-width:2px,color:#000
    classDef serviceColor fill:#FFE5F1,stroke:#CC0066,stroke-width:2px,color:#000
    classDef infraColor fill:#F0E5FF,stroke:#6600CC,stroke-width:2px,color:#000
    classDef integrationColor fill:#FFFACD,stroke:#FFD700,stroke-width:2px,color:#000
    classDef taskColor fill:#F5F5DC,stroke:#8B4513,stroke-width:2px,color:#000
    classDef clientColor fill:#E0E0E0,stroke:#808080,stroke-width:2px,color:#000

    %% External Clients
    WebApp["🌐 Web Application"]:::clientColor
    MobileApp["📱 Mobile Apps"]:::clientColor
    AdminPanel["🔧 Admin Panel"]:::clientColor

    %% Infrastructure Layer
    FastAPI["⚡ FastAPI App\n(main.py)"]:::infraColor
    Router["🔀 API Router\n(router.py)"]:::infraColor
    Middleware["🛡️ Middlewares\n(CORS, Auth, Logging)"]:::infraColor
    
    %% Database Layer
    PostgreSQL[("🗄️ PostgreSQL\nMain Database")]:::databaseColor
    Redis[("⚡ Redis\nCache & Sessions")]:::databaseColor
    RabbitMQ[("🐰 RabbitMQ\nMessage Queue")]:::databaseColor
    
    %% Authentication & Authorization
    AuthAPI["🔐 Authentication API\n/auth/login, /auth/logout"]:::authColor
    AuthService["🔑 Auth Service\nJWT, Password Hash"]:::authColor
    UserAPI["👤 Users API\n/users"]:::authColor
    UserService["👥 User Service\nCRUD, Management"]:::authColor
    
    %% Core Business Logic APIs
    AppletAPI["📋 Applets API\n/applets (CRUD)"]:::apiColor
    ActivityAPI["🎯 Activities API\n/activities (CRUD)"]:::apiColor
    AnswerAPI["📝 Answers API\n/answers (Submit/Retrieve)"]:::apiColor
    ScheduleAPI["📅 Schedule API\n/schedule (Events)"]:::apiColor
    
    %% Core Services
    AppletService["📋 Applet Service\nBusiness Logic"]:::serviceColor
    ActivityService["🎯 Activity Service\nAssessment Logic"]:::serviceColor
    AnswerService["📝 Answer Service\nResponse Processing"]:::serviceColor
    ScheduleService["📅 Schedule Service\nEvent Management"]:::serviceColor
    
    %% Database Schemas & CRUD
    UserSchema["👤 User Schema\nEncrypted Data"]:::databaseColor
    AppletSchema["📋 Applet Schema\nVersioning, History"]:::databaseColor
    ActivitySchema["🎯 Activity Schema\nItems, Flow"]:::databaseColor
    AnswerSchema["📝 Answer Schema\nEncrypted Responses"]:::databaseColor
    
    %% Supporting Features
    WorkspaceAPI["🏢 Workspaces API\n/workspaces"]:::apiColor
    InviteAPI["✉️ Invitations API\n/invitations"]:::apiColor
    AlertAPI["🚨 Alerts API\n/alerts"]:::apiColor
    FileAPI["📎 File API\n/files"]:::apiColor
    
    %% Integration APIs
    LorisAPI["🧠 Loris Integration\n/integrations/loris"]:::integrationColor
    OneUpAPI["🏥 OneUp Health\n/integrations/oneup"]:::integrationColor
    ProlificAPI["👥 Prolific\n/integrations/prolific"]:::integrationColor
    
    %% Background Tasks
    TaskWorker["⚙️ TaskIQ Worker\nBackground Tasks"]:::taskColor
    Scheduler["⏰ Task Scheduler\nPeriodic Jobs"]:::taskColor
    NotificationTask["📢 Notifications\nEmail, Push"]:::taskColor
    
    %% External Storage
    S3Storage[("☁️ AWS S3/Azure\nFile Storage")]:::databaseColor
    
    %% Flow connections
    WebApp --> FastAPI
    MobileApp --> FastAPI
    AdminPanel --> FastAPI
    
    FastAPI --> Middleware
    Middleware --> Router
    Router --> AuthAPI
    Router --> AppletAPI
    Router --> ActivityAPI
    Router --> AnswerAPI
    Router --> ScheduleAPI
    Router --> WorkspaceAPI
    Router --> InviteAPI
    Router --> AlertAPI
    Router --> FileAPI
    Router --> LorisAPI
    Router --> OneUpAPI
    Router --> ProlificAPI
    
    %% Authentication Flow
    AuthAPI --> AuthService
    AuthService --> UserService
    UserService --> UserSchema
    UserSchema --> PostgreSQL
    
    %% Core Business Flow
    AppletAPI --> AppletService
    AppletService --> AppletSchema
    AppletSchema --> PostgreSQL
    
    ActivityAPI --> ActivityService
    ActivityService --> ActivitySchema
    ActivitySchema --> PostgreSQL
    
    AnswerAPI --> AnswerService
    AnswerService --> AnswerSchema
    AnswerSchema --> PostgreSQL
    
    ScheduleAPI --> ScheduleService
    ScheduleService --> PostgreSQL
    
    %% Cross-service dependencies
    AppletService --> ActivityService
    ActivityService --> AnswerService
    ScheduleService --> AppletService
    
    %% Background processing
    FastAPI --> TaskWorker
    TaskWorker --> RabbitMQ
    Scheduler --> TaskWorker
    TaskWorker --> NotificationTask
    NotificationTask --> PostgreSQL
    
    %% Caching and sessions
    AuthService --> Redis
    AppletService --> Redis
    
    %% File storage
    FileAPI --> S3Storage
    AppletService --> S3Storage
    
    %% Integration external APIs
    LorisAPI --> |External API| ExternalLoris["🌐 Loris Platform"]
    OneUpAPI --> |External API| ExternalOneUp["🌐 OneUp Health"]
    ProlificAPI --> |External API| ExternalProlific["🌐 Prolific Platform"]
```

## Project Summary

**MindLogger** (formerly Curious) is a comprehensive digital assessment and data collection platform developed by the Child Mind Institute. This repository contains the FastAPI-based backend that powers the MindLogger ecosystem, supporting mobile apps, web applications, and administrative interfaces for research and clinical data collection.

## Core Purpose

The backend serves as the central API for:
- **Digital Assessments**: Managing psychological and behavioral assessment tools
- **Data Collection**: Secure collection and storage of research participant responses
- **User Management**: Authentication, authorization, and role-based access control
- **Scheduling**: Activity scheduling and notification systems
- **Multi-tenant Architecture**: Support for multiple research workspaces and arbitrary data storage

## Technology Stack

### Core Framework
- **Python 3.13** - Modern Python with async/await support
- **FastAPI 0.116** - High-performance async web framework
- **PostgreSQL 14+** - Primary relational database
- **SQLAlchemy 1.4** - ORM with async support
- **Alembic** - Database migration management

### Infrastructure & Services
- **Redis 5.2** - Caching and session management
- **RabbitMQ** - Message queue for background tasks
- **TaskIQ** - Distributed task processing with Redis backend
- **Azure Blob Storage / AWS S3** - File and media storage
- **Docker** - Containerization and deployment

### Development Tools
- **Ruff** - Fast Python linter and formatter
- **MyPy** - Static type checking
- **Pytest** - Comprehensive testing framework with async support
- **Pipenv** - Dependency management
- **Pre-commit hooks** - Automated code quality checks

### Monitoring & Observability
- **DataDog** - Application performance monitoring
- **Sentry SDK** - Error tracking and alerting
- **Structured Logging** - Comprehensive logging with correlation IDs
- **Health Checks** - Built-in health monitoring endpoints

## Architecture Overview

### Modular Application Structure
The codebase follows a clean architecture pattern with clear separation of concerns:

```
src/
├── apps/                       # Application modules
│   ├── activities/            # Assessment activities and items
│   ├── applets/              # Application containers for activities
│   ├── authentication/       # User auth and security
│   ├── answers/              # Response data management
│   ├── users/                # User management
│   ├── workspaces/           # Multi-tenant workspace support
│   ├── schedule/             # Activity scheduling system
│   ├── alerts/               # System alerts & notifications
│   ├── integrations/         # Third-party integrations (Loris, OneUp Health)
│   └── shared/               # Common utilities and base classes
├── config/                    # Application configuration
├── infrastructure/           # Core infrastructure
│   ├── database/             # Database models & migrations
│   ├── storage/              # File storage abstraction
│   ├── cache/                # Redis caching layer
│   └── http/                 # HTTP utilities & middleware
├── middlewares/              # Custom middleware
└── main.py                   # Application entry point
```

### Key Features

#### Assessment Management
- **Activities**: Individual assessment components with various response types
- **Activity Flows**: Sequences of activities for comprehensive assessments  
- **Applets**: Containers that package activities for deployment
- **Response Types**: Support for text, multiple choice, sliders, drawings, and specialized assessments

#### Data Security & Privacy
- **Encryption**: End-to-end encryption for sensitive data
- **Role-based Access**: Fine-grained permissions (owner, manager, coordinator, respondent)
- **Data Retention**: Configurable data retention policies
- **Audit Logging**: Comprehensive audit trails

#### Multi-tenant Architecture  
- **Workspaces**: Isolated environments for different research groups
- **Arbitrary Storage**: Support for external databases and storage systems
- **Integration APIs**: Connectors for research platforms (Loris, Prolific)

#### Scheduling & Notifications
- **Flexible Scheduling**: Time-based and event-driven activity scheduling
- **Push Notifications**: Mobile and web notification support
- **Email Communications**: Automated invitation and reminder systems

## Development Practices

### Code Quality
- **Type Safety**: Comprehensive type annotations with MyPy
- **Linting**: Consistent code style with Ruff
- **Testing**: High test coverage with pytest and async testing
- **Documentation**: Detailed API documentation with FastAPI

### Database Management
- **Migrations**: Versioned schema changes with Alembic
- **History Tracking**: Comprehensive audit trails for data changes
- **Connection Pooling**: Efficient database connection management

### Security
- **JWT Authentication**: Secure token-based authentication with PyJWT 2.10
- **Input Validation**: Pydantic 1.10 models for request/response validation
- **SQL Injection Prevention**: Parameterized queries throughout
- **Secrets Management**: Environment-based configuration

## Deployment & Operations

### Containerization
- **Docker**: Multi-stage builds for efficient deployment
- **Docker Compose**: Local development environment
- **AWS Copilot**: Production deployment configuration

### Monitoring & Observability
- **Datadog**: Application performance monitoring
- **Structured Logging**: Comprehensive logging with structlog
- **Health Checks**: Built-in health monitoring endpoints
- **Sentry**: Error tracking and alerting

### Database Support
- **Primary Database**: PostgreSQL for main application data
- **Test Database**: Isolated testing environment
- **Arbitrary Databases**: Support for external research databases

## Integration Ecosystem

### External Integrations
- **Loris**: Neuroimaging data management platform
- **OneUp Health**: Healthcare data integration
- **Prolific**: Research participant recruitment
- **Azure/AWS**: Cloud storage and services
- **Firebase**: Push notification services

### API Ecosystem
- **Admin Interface**: Web-based administration tool
- **Mobile Apps**: iOS and Android applications
- **Web Applications**: Browser-based assessment tools

## 🎯 Complete MindLogger Backend Tutorial

### 🔷 **Authentication & User Management (Orange)**
The authentication system forms the foundation of the platform:

**Key Components:**
- **`AuthAPI` (`/auth/login`, `/auth/logout`)**: Handles user authentication using JWT tokens
- **`AuthService`**: Manages password hashing (bcrypt) and token generation/validation
- **`UserService`**: Handles user CRUD operations, superuser creation, anonymous respondents
- **`UserSchema`**: Database model with encrypted personal data (first_name, last_name, email)

**Process Flow:**
1. User submits credentials to `/auth/login`
2. `AuthService` validates password against hashed version
3. JWT tokens generated (access + refresh)
4. Redis stores session data for fast lookup
5. Subsequent requests validated via JWT middleware

### 🔷 **Core Business Logic (Green)**
The main application functionality revolves around psychological assessments:

**Applets Management:**
- **`AppletAPI`** (`/applets`): CRUD operations for assessment containers
- **`AppletService`**: Business logic for applet lifecycle, versioning, publishing
- **`AppletSchema`**: Database model supporting encryption, themes, data retention

**Activities & Assessments:**
- **`ActivityAPI`** (`/activities`): Individual assessment components
- **`ActivityService`**: Manages activity items, response types, conditional logic
- **`ActivitySchema`**: Supports various response types (text, sliders, drawings, AB trails)

**Response Collection:**
- **`AnswerAPI`** (`/answers`): Handles submission and retrieval of assessment responses
- **`AnswerService`**: Processes responses, handles encryption, validates data
- **`AnswerSchema`**: Encrypted storage of participant responses

**Process Flow:**
1. Researcher creates **Applet** containing multiple **Activities**
2. Each **Activity** has **Activity Items** (questions) with specific response types
3. Participants complete assessments, submitting **Answers**
4. System validates, encrypts, and stores responses
5. Researchers access aggregated data through analytics endpoints

### 🔷 **Scheduling System (Green)**
**`ScheduleAPI`** and **`ScheduleService`** manage when assessments are available:
- Time-based scheduling (daily, weekly, custom intervals)
- Event-driven triggers
- Push notification integration
- User timezone handling

### 🔷 **Database Layer (Blue)**
PostgreSQL serves as the primary database with sophisticated features:

**Core Tables:**
- **`users`**: Encrypted user data with role-based access
- **`applets`**: Assessment containers with versioning
- **`activities`**: Individual assessment components
- **`activity_items`**: Specific questions/tasks
- **`answers`**: Encrypted participant responses
- **`applet_histories`**: Version tracking for audit trails

**Key Features:**
- **Encryption**: Sensitive data encrypted at column level
- **Versioning**: Complete history tracking for compliance
- **Multi-tenancy**: Workspace isolation
- **Audit Trails**: Comprehensive change logging

### 🔷 **Services Layer (Pink)**
Business logic is encapsulated in service classes:

**Service Pattern:**
```python
class AppletService:
    async def create_applet(self, data: AppletCreate) -> Applet:
        # 1. Validate input data
        # 2. Create database record
        # 3. Initialize version history
        # 4. Set up default permissions
        # 5. Return created applet
```

**Cross-Service Communication:**
- `AppletService` ↔ `ActivityService`: Applets contain activities
- `ActivityService` ↔ `AnswerService`: Activities receive answers
- `ScheduleService` ↔ `AppletService`: Scheduling applet availability

### 🔷 **Infrastructure (Purple)**
FastAPI provides the web framework foundation:

**`main.py`**: Application entry point
**Router System**: Modular endpoint organization
**Middlewares**: CORS, authentication, logging, request/response processing
**Exception Handling**: Centralized error management with proper HTTP status codes

### 🔷 **Integration Layer (Yellow)**
External platform connectors:

**Loris Integration**: Neuroimaging research platform connectivity
**OneUp Health**: Healthcare data integration for clinical studies
**Prolific**: Participant recruitment and management

### 🔷 **Background Processing (Brown)**
Asynchronous task processing:

**TaskIQ Worker**: Handles computationally intensive operations
**Scheduler**: Manages periodic tasks (data cleanup, notifications)
**Notification System**: Email and push notification delivery

## 🚀 **Complete User Journey Example**

1. **👨‍🔬 Researcher Registration** (Orange)
   - Creates account via `UserAPI`
   - `AuthService` generates encrypted profile
   - `UserService` creates workspace

2. **📋 Applet Creation** (Green)
   - Uses `AppletAPI` to create assessment
   - `AppletService` initializes version 1.0
   - Adds activities via `ActivityAPI`

3. **🎯 Activity Configuration** (Green)
   - Defines questions using `ActivityService`
   - Sets response types (multiple choice, sliders, etc.)
   - Configures conditional logic and scoring

4. **📅 Schedule Setup** (Green)
   - Uses `ScheduleAPI` to set availability windows
   - Configures notifications and reminders

5. **👥 Participant Invitation** (Orange + Email)
   - `InvitationAPI` sends encrypted invites
   - Background task sends email notifications

6. **📱 Participant Response** (Green + Blue)
   - Mobile app authenticates user
   - Loads scheduled activities via `ActivityAPI`
   - Submits responses to `AnswerAPI`
   - `AnswerService` encrypts and stores data

7. **📊 Data Analysis** (Blue + Integration)
   - Researcher accesses aggregated data
   - Export to external platforms (Loris, etc.)
   - Generate reports and visualizations

## 🎯 **Key Architectural Patterns**

**🔹 Clean Architecture**: Clear separation between API, Service, and Data layers
**🔹 Domain-Driven Design**: Business logic encapsulated in domain services
**🔹 CQRS Pattern**: Separate read/write operations for performance
**🔹 Event Sourcing**: Complete audit trail through history tables
**🔹 Multi-tenancy**: Workspace isolation for different research groups
**🔹 Async Processing**: Non-blocking operations for high concurrency

## 🛡️ **Security Implementation**

**🔸 End-to-End Encryption**: Sensitive data encrypted before database storage
**🔸 Role-Based Access Control**: Fine-grained permissions (Owner, Manager, Coordinator, Respondent)
**🔸 JWT Authentication**: Stateless token-based security
**🔸 Input Validation**: Pydantic models for request/response validation
**🔸 SQL Injection Prevention**: Parameterized queries throughout
**🔸 Audit Logging**: Complete change tracking for compliance

## Notable Strengths

1. **Research-focused**: Purpose-built for psychological and behavioral research
2. **Scalable Architecture**: Async design supporting high concurrency
3. **Security-first**: Comprehensive encryption and privacy controls  
4. **Extensible**: Plugin architecture for custom integrations
5. **Well-tested**: High test coverage with comprehensive test suites
6. **Developer-friendly**: Modern tooling and clear code organization

## Development Status

The project is actively maintained with:
- Regular dependency updates
- Comprehensive CI/CD pipeline
- Active test suite (pytest with coverage tracking)
- Modern Python practices (3.13 support)
- Clean architecture with separation of concerns

## API Endpoints Summary

### Authentication Endpoints
- `POST /auth/login` - User authentication
- `POST /auth/token/refresh` - Token refresh
- `POST /auth/logout` - Session termination
- `POST /auth/password/recover` - Password recovery
- `POST /auth/password/reset` - Password reset

### Core Business Endpoints
- `GET /applets` - List user applets
- `POST /applets` - Create new applet
- `GET /applets/{id}` - Retrieve applet details
- `PUT /applets/{id}` - Update applet
- `POST /applets/{id}/duplicate` - Duplicate applet
- `POST /applets/{id}/publish` - Publish applet version
- `GET /activities` - List activities
- `POST /activities` - Create new activity
- `POST /answers` - Submit activity responses
- `GET /answers` - Retrieve response data
- `GET /answers/export` - Export response data
- `GET /answers/analytics` - Response analytics

### User Management Endpoints
- `GET /users` - List users
- `POST /users` - Create new user
- `GET /users/{id}` - Retrieve user details
- `PUT /users/{id}` - Update user
- `GET /workspaces` - List workspaces
- `POST /workspaces` - Create new workspace

### Integration Endpoints
- `GET /integrations/loris` - Loris integration
- `GET /integrations/oneup` - OneUp Health integration
- `GET /integrations/prolific` - Prolific integration

This backend represents a mature, production-ready system designed specifically for research data collection with strong emphasis on data security, scalability, and developer experience.