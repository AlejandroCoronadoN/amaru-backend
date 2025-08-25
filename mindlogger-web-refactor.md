# MindLogger Web App Documentation

## Overview
The **MindLogger Web App** is a modern React-based web application that serves as the participant interface for completing assessments and surveys in the MindLogger ecosystem. Built with Vite and TypeScript, it provides a responsive, accessible, and feature-rich experience for users across all devices and browsers.

## System Architecture

### Core Technologies
- **Framework**: React 18 with TypeScript 4.6
- **Build Tool**: Vite 5.4 (next-generation frontend tooling)
- **State Management**: Redux Toolkit with Redux Persist
- **Data Fetching**: TanStack React Query v4
- **UI Framework**: Material-UI (MUI) v5
- **Routing**: React Router v6
- **Architecture**: Feature-Sliced Design (FSD)
- **Form Handling**: React Hook Form with Zod validation
- **Internationalization**: i18next with browser language detection
- **Testing**: Vitest with React Testing Library
- **Analytics**: Mixpanel integration
- **Feature Flags**: LaunchDarkly React SDK
- **Monitoring**: DataDog RUM and Sentry

### Project Structure (Feature-Sliced Design)

```
src/
├── app/                        # Application layer
│   ├── App.tsx                # Root application component
│   ├── providers/             # Global providers (Redux, Query, Theme)
│   └── system/                # System configuration (i18n, etc.)
├── entities/                   # Business entities
│   ├── activity/              # Activity domain logic and UI
│   ├── applet/                # Applet management
│   ├── user/                  # User authentication and profile
│   └── ...                    # Other domain entities
├── features/                   # User-facing features
│   ├── PassSurvey/            # Assessment completion
│   ├── Login/                 # Authentication
│   ├── AutoCompletion/        # Assessment auto-completion
│   └── ...                    # Other features
├── widgets/                    # Composite UI widgets
│   ├── Survey/                # Survey completion widget
│   ├── ActivityGroups/        # Activity listing and management
│   └── ...                    # Other widgets
├── pages/                      # Page components and routing
├── shared/                     # Shared infrastructure
│   ├── api/                   # API client and services
│   ├── ui/                    # Reusable UI components
│   ├── utils/                 # Utility functions
│   └── constants/             # Application constants
└── assets/                     # Static assets and resources
```

## Core Entities

### 1. Activity Entity (`entities/activity/`)
**Purpose**: Manages individual assessment activities and their interactive components.

**Key Components**:
- **Activity Items**: Interactive question/response components
- **Item Types**: Comprehensive set of input types
- **Response Collection**: Data capture and validation
- **Progress Tracking**: Activity completion monitoring

**Supported Item Types**:
- **Text Input**: Short and paragraph text responses
- **Multiple Choice**: Radio buttons and checkboxes
- **Slider**: Numeric range selection with custom styling
- **Date/Time**: Date and time picker components
- **Matrix**: Multi-dimensional response grids
- **Selector**: Dropdown selection components
- **Phrasal Template**: Dynamic text template completion
- **Action Plan**: Interactive planning and goal-setting
- **Audio Player**: Media playback with response capture
- **Health Record Data**: Integration with health data providers

### 2. Applet Entity (`entities/applet/`)
**Purpose**: Handles applet discovery, enrollment, and consent management.

**Key Features**:
- **Applet Discovery**: Browse and search available applets
- **Enrollment Process**: Join applets with proper consent
- **Consent Management**: Handle consent forms and agreements
- **Applet Information**: Display applet details and requirements

### 3. User Entity (`entities/user/`)
**Purpose**: User authentication, profile management, and session handling.

**Features**:
- **Authentication**: Login, logout, and session management
- **Profile Management**: User profile and preferences
- **Multi-language Support**: Language selection and persistence
- **Account Recovery**: Password reset and recovery flows

## Key Features

### 1. Assessment Engine (`features/PassSurvey/`)
**Purpose**: Core assessment completion functionality with advanced features.

**Components**:
- **Survey Layout**: Responsive assessment interface
- **Progress Tracking**: Visual progress indicators
- **Timer Management**: Item and entity-level timing
- **Answer Collection**: Secure response capture
- **Summary Generation**: Post-assessment summaries

**Advanced Features**:
- **Conditional Logic**: Dynamic question flow based on responses
- **Skip Patterns**: Intelligent question skipping
- **Data Validation**: Real-time response validation
- **Auto-save**: Automatic progress saving
- **Resume Capability**: Continue interrupted assessments
- **Multi-informant Support**: Multiple respondent types

### 2. Authentication System (`features/Login/`, `features/Signup/`)
**Purpose**: Comprehensive user authentication and account management.

**Features**:
- **Email/Password Login**: Standard authentication
- **Account Registration**: New user signup process
- **Password Recovery**: Forgot password workflow
- **Password Change**: Secure password updates
- **Session Management**: Automatic session handling
- **Remember Me**: Persistent login options

### 3. Auto-Completion (`features/AutoCompletion/`)
**Purpose**: Automated assessment completion for testing and demonstration.

**Features**:
- **Smart Completion**: Intelligent response generation
- **Progress Simulation**: Realistic completion timing
- **Validation Testing**: Ensure proper form validation
- **Demo Mode**: Demonstration capabilities

### 4. Invitation System (`features/InvitationAccept/`, `features/InvitationDecline/`)
**Purpose**: Handle applet invitations and access management.

**Features**:
- **Invitation Processing**: Accept or decline invitations
- **Access Validation**: Verify invitation permissions
- **Notification Handling**: Invitation status updates
- **Redirect Management**: Post-invitation navigation

## Shared Infrastructure

### API Layer (`shared/api/`)
**Architecture**: Centralized API client with React Query integration.

**Features**:
- **HTTP Client**: Axios-based API communication
- **Request Interceptors**: Authentication and error handling
- **Response Caching**: Intelligent caching with React Query
- **Error Handling**: Comprehensive error management
- **Type Safety**: Full TypeScript integration

**API Services**:
- **Activity API**: Activity data and completion
- **Applet API**: Applet management and discovery
- **User API**: Authentication and profile management
- **Answer API**: Response submission and retrieval
- **Event API**: Event logging and tracking

### UI Components (`shared/ui/`)
**Component Library**: Comprehensive set of reusable components.

**Categories**:
- **Layout Components**: Boxes, containers, grids
- **Form Components**: Inputs, buttons, selectors
- **Display Components**: Cards, lists, tables
- **Feedback Components**: Alerts, modals, tooltips
- **Navigation Components**: Breadcrumbs, tabs, menus
- **Data Visualization**: Charts, progress bars, indicators

### Utilities (`shared/utils/`)
**Utility Functions**: Common functionality across the application.

**Categories**:
- **Data Transformation**: Format and parse data
- **Validation**: Form and data validation
- **Encryption**: Client-side encryption utilities
- **Date/Time**: Date manipulation and formatting
- **Storage**: Local and secure storage management
- **Analytics**: Event tracking and user behavior
- **Responsive**: Device and screen size detection

## Responsive Design & Accessibility

### Multi-Device Support
- **Desktop Optimization**: Full-featured desktop experience
- **Tablet Compatibility**: Touch-friendly tablet interface
- **Mobile Responsive**: Optimized mobile layouts
- **Progressive Enhancement**: Graceful degradation across devices

### Accessibility Features
- **WCAG 2.1 AA Compliance**: Web accessibility standards
- **Keyboard Navigation**: Full keyboard support
- **Screen Reader Support**: ARIA labels and semantic HTML
- **High Contrast**: Accessible color schemes
- **Focus Management**: Proper focus handling
- **Text Scaling**: Support for text size adjustments

### Internationalization
- **Multi-language Support**: English, Spanish, French, Greek
- **RTL Support**: Right-to-left language compatibility
- **Locale-specific Formatting**: Dates, numbers, currencies
- **Dynamic Language Switching**: Runtime language changes
- **Translation Management**: Efficient translation workflows

## Performance Optimization

### Build Optimization
- **Vite Build System**: Fast development and optimized production builds
- **Code Splitting**: Automatic route-based code splitting
- **Tree Shaking**: Eliminate unused code
- **Asset Optimization**: Image and font optimization
- **Bundle Analysis**: Monitor and optimize bundle sizes

### Runtime Performance
- **React Query Caching**: Intelligent data caching
- **Memoization**: React.memo and useMemo optimizations
- **Lazy Loading**: Component and route lazy loading
- **Virtual Scrolling**: Efficient large list rendering
- **Debounced Inputs**: Optimized user input handling

### Network Optimization
- **Request Deduplication**: Prevent duplicate API calls
- **Background Sync**: Offline capability with sync
- **Compression**: Gzip/Brotli compression support
- **CDN Integration**: Static asset delivery optimization
- **Service Worker**: Caching and offline functionality

## Security Features

### Data Protection
- **Client-side Encryption**: Sensitive data encryption
- **Secure Storage**: Encrypted local storage
- **XSS Protection**: Cross-site scripting prevention
- **CSRF Protection**: Cross-site request forgery protection
- **Content Security Policy**: CSP headers for security

### Authentication Security
- **JWT Token Management**: Secure token handling
- **Automatic Token Refresh**: Seamless session management
- **Secure Logout**: Complete session cleanup
- **Session Timeout**: Automatic timeout handling
- **Multi-tab Synchronization**: Consistent auth state

## Development Experience

### Developer Tools
- **Hot Module Replacement**: Fast development iteration
- **TypeScript Integration**: Full type safety
- **ESLint Configuration**: Code quality enforcement
- **Prettier Integration**: Consistent code formatting
- **Husky Git Hooks**: Pre-commit quality checks

### Testing Strategy
- **Unit Testing**: Vitest with React Testing Library
- **Component Testing**: Isolated component tests
- **Integration Testing**: Feature integration tests
- **E2E Testing**: End-to-end user flow testing
- **Coverage Reporting**: Comprehensive test coverage

### Build & Deployment
- **Environment Configuration**: Multi-environment support
- **Feature Flags**: LaunchDarkly integration
- **Analytics Integration**: Mixpanel and DataDog
- **Error Monitoring**: Sentry error tracking
- **Performance Monitoring**: Real user monitoring

## Integration Points

### Backend Integration
- **API Communication**: RESTful API integration
- **Real-time Updates**: WebSocket support for live updates
- **File Upload**: Secure file upload handling
- **Data Synchronization**: Bi-directional data sync

### External Services
- **LaunchDarkly**: Feature flag management
- **Mixpanel**: User behavior analytics
- **DataDog**: Application performance monitoring
- **Sentry**: Error tracking and reporting
- **OneUpHealth**: Health data integration

### Mobile App Coordination
- **Deep Linking**: Seamless mobile app integration
- **Data Consistency**: Shared data models
- **Feature Parity**: Consistent feature availability
- **Progressive Web App**: PWA capabilities for mobile

---

## Architecture Diagram

```mermaid
graph TB
    subgraph "MindLogger Web App"
        A[React App] --> B[App Providers]
        
        subgraph "Application Layer"
            C[Redux Store]
            D[React Query]
            E[Router]
            F[Theme Provider]
        end
        
        subgraph "Entities"
            G[Activity Entity]
            H[Applet Entity]
            I[User Entity]
            J[Answer Entity]
        end
        
        subgraph "Features"
            K[PassSurvey]
            L[Authentication]
            M[AutoCompletion]
            N[Invitations]
        end
        
        subgraph "Widgets"
            O[Survey Widget]
            P[Activity Groups]
            Q[Header/Footer]
        end
        
        subgraph "Shared Infrastructure"
            R[API Client]
            S[UI Components]
            T[Utilities]
            U[Constants]
        end
        
        B --> C
        B --> D
        B --> E
        B --> F
        
        E --> K
        E --> L
        E --> M
        E --> N
        
        K --> O
        L --> P
        M --> Q
        
        K --> G
        L --> I
        M --> H
        N --> J
        
        G --> R
        H --> R
        I --> R
        J --> R
        
        O --> S
        P --> S
        Q --> S
        
        R --> T
        S --> T
    end
    
    subgraph "External Services"
        V[MindLogger Backend]
        W[LaunchDarkly]
        X[Mixpanel]
        Y[DataDog]
        Z[Sentry]
    end
    
    subgraph "Browser APIs"
        AA[Local Storage]
        BB[Service Worker]
        CC[Web APIs]
    end
    
    R --> V
    B --> W
    B --> X
    B --> Y
    B --> Z
    
    T --> AA
    A --> BB
    G --> CC
    
    style A fill:#e1f5fe
    style K fill:#f3e5f5
    style G fill:#e8f5e8
    style R fill:#fff3e0
```

This web application provides participants with a modern, accessible, and feature-rich platform for completing assessments while maintaining high performance, security, and user experience standards across all devices and browsers.

## Quality Assurance

### Code Quality
- **TypeScript**: Full type safety and IDE support
- **ESLint**: Comprehensive linting rules
- **Prettier**: Consistent code formatting
- **Husky**: Pre-commit hooks for quality gates
- **SonarQube**: Code quality analysis

### Testing Coverage
- **Unit Tests**: Component and utility testing
- **Integration Tests**: Feature integration testing
- **E2E Tests**: Complete user journey testing
- **Visual Regression**: UI consistency testing
- **Performance Tests**: Load and performance testing

### Monitoring & Analytics
- **Real User Monitoring**: DataDog RUM integration
- **Error Tracking**: Sentry error monitoring
- **User Analytics**: Mixpanel behavior tracking
- **Performance Metrics**: Core Web Vitals monitoring
- **Feature Usage**: LaunchDarkly feature analytics
