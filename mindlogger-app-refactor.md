# MindLogger Mobile App Documentation

## Overview
The **MindLogger Mobile App** is a React Native application that serves as the participant-facing interface for the MindLogger ecosystem. It enables users to complete assessments, cognitive tasks, and surveys on both iOS and Android devices with offline capability and comprehensive data collection features.

## System Architecture

### Core Technologies
- **Framework**: React Native 0.79 with TypeScript 5.0
- **Architecture**: Feature-Sliced Design (FSD)
- **State Management**: Redux Toolkit with Redux Persist
- **Data Fetching**: TanStack Query (React Query) v4
- **Navigation**: React Navigation v7
- **UI Framework**: Tamagui with custom theming
- **Animation**: React Native Reanimated v3 + Moti
- **HTTP Client**: Axios with retry logic
- **Form Handling**: React Hook Form with Zod validation
- **Internationalization**: i18next with react-i18next
- **Analytics**: Mixpanel React Native
- **Feature Flags**: LaunchDarkly React Native SDK

### Project Structure (Feature-Sliced Design)

```
src/
├── app/                        # Application layer
│   ├── model/migrations/       # Data migration system
│   └── ui/AppProvider/         # Root providers & configuration
├── entities/                   # Business entities
│   ├── activity/              # Assessment activities
│   ├── applet/                # Applet management
│   ├── identity/              # User authentication
│   ├── notification/          # Push notifications
│   └── ...                    # Other domain entities
├── features/                   # User-facing features
│   ├── auth/                  # Authentication flows
│   ├── pass-survey/           # Survey completion
│   ├── streaming/             # Real-time data streaming
│   └── ...                    # Other features
├── shared/                     # Shared infrastructure
│   ├── api/                   # API services & DTOs
│   ├── lib/                   # Utilities & helpers
│   └── ui/                    # Reusable UI components
├── screens/                    # Screen components & navigation
├── widgets/                    # Composite UI widgets
└── jobs/                      # Background tasks
```

## Core Entities

### 1. Activity Entity (`entities/activity/`)
**Purpose**: Manages individual assessment activities and their execution.

**Key Components**:
- **Activity Models**: Data structures for different activity types
- **Activity Cards**: UI components for activity display
- **Time Status**: Activity scheduling and timing logic
- **Activity Flow**: Sequential activity execution

**Features**:
- Multiple activity types (surveys, cognitive tasks, drawing, etc.)
- Offline activity completion
- Progress tracking and resumption
- Time-based availability windows

### 2. Applet Entity (`entities/applet/`)
**Purpose**: Handles applet metadata, analytics, and consent management.

**Key Components**:
- **Applet Models**: Data structures and business logic
- **Applet Cards**: Visual representation of applets
- **Analytics**: Data visualization and reporting
- **Consent Management**: User consent workflows

**Features**:
- Applet discovery and enrollment
- Consent management and tracking
- Usage analytics and insights
- Multi-language support

### 3. Identity Entity (`entities/identity/`)
**Purpose**: User authentication and account management.

**Key Components**:
- **Authentication API**: Login, signup, password recovery
- **Identity Models**: User profile and session management
- **Security**: Token management and encryption

**Features**:
- Email/password authentication
- Password recovery workflows
- Secure token storage
- Multi-factor authentication support

### 4. Notification Entity (`entities/notification/`)
**Purpose**: Push notification system and local reminders.

**Key Components**:
- **Notification Models**: Scheduling and delivery logic
- **Background Jobs**: Notification processing
- **Permission Management**: User notification preferences

**Features**:
- Scheduled activity reminders
- Real-time push notifications
- Local notification fallbacks
- Rich notification content

## Key Features

### 1. Assessment Engine (`features/pass-survey/`)
**Purpose**: Core survey and assessment completion functionality.

**Components**:
- **Activity Items**: Individual question/response components
- **Progress Tracking**: Survey completion monitoring
- **Response Collection**: Data capture and validation
- **Stepper Navigation**: Multi-step survey navigation

**Supported Item Types**:
- Text input and long text
- Single/multiple choice questions
- Slider and numeric inputs
- Date and time pickers
- Audio/video recording
- Photo capture
- Drawing/sketching
- Geolocation capture

### 2. Cognitive Assessment Tasks
**Purpose**: Specialized cognitive and performance assessments.

**Task Types**:
- **Flanker Task** (`entities/flanker/`): Attention and inhibitory control
- **A-B Trails** (`entities/abTrail/`): Executive function assessment  
- **Stability Tracker** (`entities/stabilityTracker/`): Motor stability testing
- **Unity Games** (`entities/unity/`): 3D cognitive assessments

**Features**:
- High-precision timing and response capture
- Native iOS performance optimizations
- Real-time data streaming
- Comprehensive result analytics

### 3. Offline Capability
**Purpose**: Complete functionality without internet connection.

**Features**:
- Offline applet synchronization
- Local data storage with encryption
- Background sync when connected
- Conflict resolution for concurrent edits

### 4. Real-Time Streaming (`features/streaming/`)
**Purpose**: Live data transmission during assessments.

**Features**:
- TCP socket connections
- Real-time response streaming
- Connection status monitoring
- Automatic reconnection handling

## Shared Infrastructure

### API Layer (`shared/api/`)
**Services Architecture**:
- **Applet Service**: Applet management and synchronization
- **Activity Service**: Activity data and execution
- **Identity Service**: Authentication and user management
- **Answer Service**: Response submission and retrieval
- **File Service**: Media upload and download
- **Analytics Service**: Usage data and insights

**Features**:
- Automatic retry logic with exponential backoff
- Request/response interceptors
- Data transformation and validation
- Offline queue management

### UI Components (`shared/ui/`)
**Component Categories**:
- **Form Components**: Inputs, dropdowns, date pickers
- **Survey Components**: Question types and response collectors
- **Navigation**: Custom navigation elements
- **Charts**: Data visualization components
- **Media**: Audio/video players and recorders

### Utilities (`shared/lib/`)
**Core Utilities**:
- **Encryption**: AES encryption for sensitive data
- **Analytics**: Event tracking and user behavior
- **Permissions**: Device permission management
- **Storage**: Secure local storage abstraction
- **Timers**: Precise timing for assessments
- **Validation**: Data validation schemas

## Mobile Platform Features

### iOS Specific
- **Native Flanker Implementation**: Swift-based performance task
- **Unity Integration**: 3D assessment games
- **Background Fetch**: Automatic data synchronization
- **Push Notifications**: APNs integration
- **Keychain Storage**: Secure credential storage

### Android Specific
- **Background Services**: Long-running data collection
- **File Provider**: Secure file sharing
- **Notification Channels**: Categorized notifications
- **Biometric Authentication**: Fingerprint/face unlock
- **Storage Access Framework**: File management

### Cross-Platform
- **React Native Reanimated**: Smooth 60fps animations
- **Gesture Handler**: Advanced touch interactions
- **Vector Icons**: Scalable icon library
- **Linear Gradient**: Visual design elements
- **NetInfo**: Network connectivity monitoring

## Data Management

### Local Storage
- **MMKV**: High-performance key-value storage
- **SQLite**: Structured data with complex queries
- **Redux Persist**: State persistence across app launches
- **File System**: Media and document storage

### Synchronization
- **Incremental Sync**: Only changed data transmission
- **Conflict Resolution**: Merge strategies for concurrent edits
- **Queue Management**: Offline operation queuing
- **Background Sync**: Automatic synchronization

### Security
- **End-to-End Encryption**: AES-256 encryption for sensitive data
- **Secure Storage**: Platform-specific secure storage APIs
- **Certificate Pinning**: API security validation
- **Data Anonymization**: Privacy-preserving analytics

## Development & Build System

### Environment Configuration
- **Multiple Environments**: Dev, QA, Staging, UAT, Production
- **Feature Flags**: LaunchDarkly integration for feature rollouts
- **Build Variants**: Different configurations per environment
- **Code Signing**: Automated certificate management

### Testing
- **Unit Tests**: Jest with React Native Testing Library
- **Integration Tests**: API and component integration
- **E2E Tests**: Automated user flow testing
- **Performance Tests**: Memory and CPU profiling

### CI/CD Pipeline
- **Fastlane**: Automated build and deployment
- **Code Quality**: ESLint, TypeScript, Prettier
- **Security Scanning**: Dependency vulnerability checks
- **App Store Deployment**: Automated release management

## Integration Points

### Backend Services
- **Primary API**: `mindlogger-backend-refactor`
- **Real-time Streaming**: WebSocket/TCP connections
- **File Storage**: S3-compatible media storage
- **Push Notifications**: Firebase Cloud Messaging

### External Services
- **Analytics**: Mixpanel for user behavior tracking
- **Crash Reporting**: Firebase Crashlytics
- **Feature Flags**: LaunchDarkly for feature management
- **Health Integration**: 1UpHealth for medical data

### Admin Integration
- **Applet Distribution**: Receive applets from admin panel
- **User Management**: Account creation and permissions
- **Data Export**: Response data for analysis
- **Real-time Monitoring**: Live participant activity

---

## Architecture Diagram

```mermaid
graph TB
    subgraph "MindLogger Mobile App"
        A[App Entry Point] --> B[AppProvider]
        
        subgraph "App Layer"
            B --> C[Navigation Provider]
            B --> D[Redux Provider]
            B --> E[Query Provider]
            B --> F[Analytics Provider]
        end
        
        subgraph "Entities"
            G[Activity Entity]
            H[Applet Entity]
            I[Identity Entity]
            J[Notification Entity]
            K[Flanker Entity]
            L[AbTrail Entity]
        end
        
        subgraph "Features"
            M[Pass Survey]
            N[Authentication]
            O[Streaming]
            P[Analytics Chart]
        end
        
        subgraph "Shared Infrastructure"
            Q[API Services]
            R[UI Components]
            S[Utilities]
            T[Storage]
        end
        
        C --> G
        C --> H
        C --> I
        
        M --> G
        M --> H
        N --> I
        O --> J
        
        G --> Q
        H --> Q
        I --> Q
        
        M --> R
        N --> R
        O --> R
        
        Q --> S
        R --> S
        G --> T
        H --> T
    end
    
    subgraph "External Services"
        U[MindLogger Backend]
        V[Firebase Services]
        W[LaunchDarkly]
        X[Mixpanel]
        Y[1UpHealth]
    end
    
    Q --> U
    F --> V
    B --> W
    F --> X
    Q --> Y
    
    style A fill:#e1f5fe
    style M fill:#f3e5f5
    style G fill:#e8f5e8
    style Q fill:#fff3e0
```

This mobile application provides participants with a comprehensive, offline-capable platform for completing assessments while maintaining the highest standards of data security and user experience across both iOS and Android platforms.
