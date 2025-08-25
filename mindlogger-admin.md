# MindLogger Admin Panel Documentation

## Overview
The **MindLogger Admin Panel** is a React-based web application that provides administrative functionality for the MindLogger ecosystem. It serves as the primary interface for researchers, clinicians, and administrators to manage applets, participants, data collection, and system configurations.

## System Architecture

### Core Technologies
- **Framework**: React 18 with TypeScript
- **State Management**: Redux Toolkit with RTK Query
- **UI Framework**: Material-UI (MUI) v5
- **Routing**: React Router v6
- **Build System**: Create React App with react-app-rewired
- **HTTP Client**: Axios
- **Form Handling**: React Hook Form with Yup validation
- **Internationalization**: i18next

### Project Structure

```
src/
├── modules/                 # Feature modules
│   ├── Auth/               # Authentication & user management
│   ├── Builder/            # Applet creation & editing
│   ├── Dashboard/          # Main dashboard & data management
│   └── Library/            # Applet library & templates
├── shared/                 # Shared utilities & components
│   ├── api/               # API configuration & clients
│   ├── components/        # Reusable UI components
│   ├── hooks/             # Custom React hooks
│   ├── layouts/           # Layout components
│   ├── state/             # Global state management
│   ├── styles/            # Theme & styling
│   └── utils/             # Utility functions
├── routes/                # Application routing
├── redux/                 # Redux store configuration
└── resources/             # Internationalization resources
```

## Core Modules

### 1. Authentication Module (`modules/Auth/`)
**Purpose**: Handles user authentication, authorization, and account management.

**Key Components**:
- **Login**: User sign-in with email/password
- **SignUp**: New user registration
- **RecoverPassword**: Password recovery workflow
- **ResetPassword**: Password reset functionality

**Features**:
- JWT token management
- Multi-factor authentication support
- Session management
- Role-based access control

### 2. Builder Module (`modules/Builder/`)
**Purpose**: Comprehensive applet creation and editing interface.

**Key Features**:
- **Applet Creation**: Build custom assessment applets
- **Activity Builder**: Create individual activities within applets
- **Activity Flow**: Design conditional logic and branching
- **Item Types**: Support for multiple question/response types
- **Performance Tasks**: Specialized cognitive assessments
- **Media Management**: Upload and manage images, audio, video
- **Conditional Logic**: Complex branching and skip patterns
- **Report Configuration**: Define data export and reporting

**Sub-modules**:
- `AboutApplet/`: Applet metadata and settings
- `Activities/`: Activity management
- `ActivityItems/`: Individual question/item creation
- `ActivityFlow/`: Conditional logic and flow control
- `PerformanceTasks/`: Cognitive assessment tools
- `BuilderAppletSettings/`: Global applet configuration

### 3. Dashboard Module (`modules/Dashboard/`)
**Purpose**: Main interface for data management, participant monitoring, and system administration.

**Key Features**:
- **Participant Management**: Add, edit, and manage study participants
- **Data Collection**: Monitor response data and completion rates
- **Activity Assignment**: Assign specific activities to participants
- **Data Export**: Export participant data in various formats
- **Analytics**: View usage statistics and completion metrics
- **Alert Management**: Handle system alerts and notifications

**Sub-modules**:
- Participant management
- Data review and export
- Activity assignment
- Alert monitoring
- Usage analytics

### 4. Library Module (`modules/Library/`)
**Purpose**: Manage applet templates and shared resources.

**Features**:
- Browse available applet templates
- Import/export applets
- Share applets between workspaces
- Version management

## Shared Infrastructure

### API Layer (`shared/api/`)
- **apiClient**: Base HTTP client configuration
- **authApiClient**: Authenticated API client with token management
- **RTK Query**: Modern data fetching with caching
- Automatic token refresh and error handling

### Component Library (`shared/components/`)
Comprehensive set of reusable UI components:
- **Form Components**: Input fields, dropdowns, date pickers
- **Data Display**: Tables, charts, cards
- **Navigation**: Menus, breadcrumbs, tabs
- **Feedback**: Modals, alerts, tooltips
- **Media**: File uploaders, image croppers, media players

### State Management (`shared/state/`)
Global application state using Redux Toolkit:
- **Applet State**: Current applet data and metadata
- **Alert State**: System notifications and alerts
- **Banner State**: UI banners and announcements
- **Workspace State**: Multi-tenant workspace management

### Utilities (`shared/utils/`)
Common utility functions for:
- Data validation and transformation
- Date/time formatting
- Encryption and security
- File handling
- API response processing

## Key Features

### 1. Multi-Tenant Architecture
- **Workspaces**: Isolated environments for different organizations
- **Role-Based Access**: Granular permissions system
- **Data Isolation**: Secure separation of tenant data

### 2. Advanced Form Builder
- **Drag-and-Drop Interface**: Intuitive applet construction
- **Rich Question Types**: Text, multiple choice, sliders, media responses
- **Conditional Logic**: Complex branching and skip patterns
- **Validation Rules**: Custom validation for responses
- **Media Integration**: Images, audio, video in questions

### 3. Data Management
- **Real-time Monitoring**: Live participant response tracking
- **Flexible Export**: Multiple data formats (CSV, JSON, Excel)
- **Data Visualization**: Charts and graphs for response analysis
- **Audit Trail**: Complete history of changes and actions

### 4. Security & Compliance
- **End-to-End Encryption**: Secure data transmission and storage
- **HIPAA Compliance**: Healthcare data protection standards
- **Audit Logging**: Comprehensive activity tracking
- **Access Controls**: Fine-grained permission system

## Integration Points

### Backend API
- **Primary Backend**: `mindlogger-backend-refactor`
- **Report Server**: `mindlogger-report-server` for data export
- **Authentication**: Centralized auth service
- **File Storage**: Media upload and management

### Client Applications
- **Web App**: `mindlogger-web-refactor` (participant interface)
- **Mobile App**: `mindlogger-app-refactor` (iOS/Android)

### External Services
- **LaunchDarkly**: Feature flag management
- **Mixpanel**: Analytics and user tracking
- **DataDog**: Application monitoring and logging
- **Sentry**: Error tracking and reporting

## Development Workflow

### Environment Setup
1. Node.js 22+ required
2. Copy `.env.example` to `.env`
3. Configure backend API endpoint
4. Install dependencies: `npm install`
5. Start development server: `npm start`

### Testing
- **Unit Tests**: Jest + React Testing Library
- **Coverage**: `npm run test:coverage`
- **Linting**: ESLint with TypeScript support
- **Type Checking**: TypeScript strict mode

### Build & Deployment
- **Production Build**: `npm run build`
- **CI/CD**: Jenkins pipeline for automated deployment
- **Environment Variables**: Configuration for different environments

## Technical Considerations

### Performance
- **Code Splitting**: Lazy-loaded routes and components
- **Bundle Optimization**: Tree shaking and minification
- **Caching**: RTK Query for API response caching
- **Memoization**: React.memo and useMemo for expensive operations

### Accessibility
- **WCAG 2.1 AA**: Web accessibility compliance
- **Keyboard Navigation**: Full keyboard support
- **Screen Reader**: ARIA labels and semantic HTML
- **Color Contrast**: High contrast design system

### Scalability
- **Modular Architecture**: Feature-based module organization
- **State Management**: Efficient Redux patterns
- **API Design**: RESTful with pagination support
- **Component Reusability**: Shared component library

---

## Architecture Diagram

```mermaid
graph TB
    subgraph "MindLogger Admin Panel"
        A[App.tsx] --> B[AppRoutes]
        B --> C[BaseLayout]
        B --> D[AuthLayout]
        
        subgraph "Core Modules"
            E[Auth Module]
            F[Builder Module]
            G[Dashboard Module]
            H[Library Module]
        end
        
        subgraph "Shared Infrastructure"
            I[API Layer]
            J[Component Library]
            K[State Management]
            L[Utilities]
        end
        
        C --> E
        C --> F
        C --> G
        C --> H
        
        E --> I
        F --> I
        G --> I
        H --> I
        
        E --> J
        F --> J
        G --> J
        H --> J
        
        E --> K
        F --> K
        G --> K
        H --> K
    end
    
    subgraph "External Services"
        M[MindLogger Backend]
        N[Report Server]
        O[LaunchDarkly]
        P[Mixpanel]
        Q[DataDog]
    end
    
    I --> M
    I --> N
    A --> O
    A --> P
    A --> Q
    
    style A fill:#e1f5fe
    style F fill:#f3e5f5
    style G fill:#e8f5e8
    style I fill:#fff3e0
```

This admin panel serves as the central control hub for the entire MindLogger ecosystem, providing researchers and administrators with powerful tools for creating assessments, managing participants, and analyzing data while maintaining the highest standards of security and compliance.
