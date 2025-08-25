# MindLogger Report Server Documentation

## Overview
The **MindLogger Report Server** is a specialized Node.js/TypeScript service dedicated to generating comprehensive PDF reports from MindLogger assessment data. It provides secure, encrypted PDF generation with advanced data visualization, conditional logic processing, and multi-format export capabilities.

## System Architecture

### Core Technologies
- **Runtime**: Node.js 20+ with TypeScript 5.6
- **Framework**: Express.js 4.18
- **PDF Generation**: Puppeteer 24.7 with Chromium
- **PDF Processing**: pdf-lib 1.17 and muhammara 5.3
- **Database**: SQLite3 5.0 for local storage
- **Encryption**: RSA-4096 and AWS KMS integration
- **Markdown Processing**: markdown-it 14.1 with plugins
- **Feature Flags**: LaunchDarkly Node SDK
- **Monitoring**: DataDog tracing integration

### Project Structure

```
src/
├── app.ts                      # Main application entry point
├── core/                       # Core utilities and services
│   ├── helpers/               # Utility functions
│   ├── interfaces/            # TypeScript interfaces
│   └── services/              # Core services (Logger, FeatureFlags)
├── db.ts                      # Database operations
├── encryption.ts              # RSA encryption utilities
├── encryption-dh.ts           # Diffie-Hellman key exchange
├── models/                    # Data models
│   ├── activity.ts           # Activity data models
│   ├── applet.ts             # Applet data models
│   └── item.ts               # Activity item models
├── modules/                   # Feature modules
│   ├── report/               # PDF report generation
│   └── server/               # Server management
├── pdf-utils.ts              # PDF generation and processing
└── static/                   # Static assets and styles
```

## Core Functionality

### 1. PDF Report Generation (`modules/report/`)
**Purpose**: Generate comprehensive, formatted PDF reports from assessment data.

**Key Features**:
- **HTML-to-PDF Conversion**: Puppeteer-based PDF generation
- **Responsive Layouts**: A4 format with proper margins
- **Rich Formatting**: CSS styling with custom themes
- **Data Visualization**: Charts, graphs, and score summaries
- **Conditional Content**: Dynamic content based on responses
- **Multi-language Support**: Internationalized content

**Report Components**:
- **Header/Footer**: Branded report headers with metadata
- **Splash Screen**: Applet branding and introduction
- **Activity Summaries**: Individual activity results
- **Score Calculations**: Computed scores and analytics
- **Alert Notifications**: Flagged responses and alerts
- **Response Data**: Formatted participant responses

### 2. Data Processing & Analysis
**Purpose**: Process and analyze assessment responses for report generation.

**Capabilities**:
- **Response Decryption**: Decrypt encrypted assessment responses
- **Conditional Logic**: Process complex branching logic
- **Score Calculation**: Compute derived scores and metrics
- **Data Validation**: Validate response data integrity
- **Aggregation**: Combine multiple activity responses
- **Filtering**: Apply data filters and transformations

**Supported Data Types**:
- Text responses (short and long form)
- Multiple choice selections
- Slider and numeric values
- Date/time responses
- Media file references
- Drawing/sketch data
- Performance task results

### 3. Security & Encryption
**Purpose**: Ensure secure handling of sensitive assessment data.

**Security Features**:
- **RSA-4096 Encryption**: Strong asymmetric encryption
- **AWS KMS Integration**: Cloud-based key management
- **Password Protection**: PDF password encryption
- **Key Rotation**: Support for key rotation
- **Data Anonymization**: Remove identifying information
- **Secure Storage**: Encrypted temporary file storage

**Encryption Workflow**:
1. Receive encrypted payload from backend
2. Decrypt using private RSA key
3. Process and generate report
4. Encrypt PDF with password
5. Clean up temporary files

### 4. Markdown Processing
**Purpose**: Advanced markdown rendering for rich content formatting.

**Supported Extensions**:
- **markdown-it-abbr**: Abbreviation definitions
- **markdown-it-container**: Custom containers and callouts
- **markdown-it-deflist**: Definition lists
- **markdown-it-emoji**: Emoji support
- **markdown-it-footnote**: Footnote references
- **markdown-it-html5-embed**: Embedded media
- **markdown-it-imsize**: Image sizing
- **markdown-it-task-lists**: Interactive task lists

**Features**:
- **Variable Replacement**: Dynamic content substitution
- **Conditional Rendering**: Show/hide content based on conditions
- **HTML Conversion**: Clean HTML output for PDF generation
- **Sanitization**: XSS protection and content filtering

## API Endpoints

### Report Generation
```
POST /send-pdf-report?activityId={id}&activityFlowId={flowId}
```
**Purpose**: Generate and return encrypted PDF report.

**Request Body**:
```typescript
{
  payload: string,           // Encrypted report data
  reportPublicKey: string,   // Public key for encryption
  reportIncludeUserId: boolean,
  reportIncludeCaseId: boolean,
  reportEmailBody: string
}
```

**Response**: Encrypted PDF file with metadata

### Server Management
```
PUT /verify
POST /set-password
POST /decrypt-user-responses
```

**Functions**:
- **verify**: Verify server public key
- **set-password**: Set applet encryption password
- **decrypt-user-responses**: Decrypt user response data

### Health Checks
```
GET /          # Server status with build version
GET /liveness  # Liveness probe for orchestration
GET /readiness # Readiness probe for load balancing
```

## Data Models

### Applet Entity
```typescript
interface AppletEntity {
  id: string;
  displayName: string;
  description: object;
  image?: string;
  watermark?: string;
  theme?: ThemeEntity;
  reportServerIp?: string;
  reportPublicKey?: string;
  reportRecipients?: string[];
  reportIncludeUserId?: boolean;
  reportIncludeCaseId?: boolean;
  reportEmailBody?: string;
}
```

### Activity Entity
```typescript
interface ActivityEntity {
  id: string;
  name: string;
  description: object;
  splashScreen?: string;
  image?: string;
  showAllAtOnce: boolean;
  isSkippable: boolean;
  isReviewable: boolean;
  responseIsEditable: boolean;
  items: ActivityItemEntity[];
  conditionalLogic?: ConditionalLogic[];
  scoreSettings?: ScoreSettings[];
  reports?: ReportConfig[];
}
```

### Activity Response
```typescript
interface ActivityResponse {
  activityId: string;
  version: string;
  data: ResponseData[];
  userId: string;
  startTime: string;
  endTime: string;
  userPublicKey?: string;
}
```

## PDF Generation Pipeline

### 1. Data Reception & Validation
- Receive encrypted payload from backend API
- Validate request parameters and structure
- Decrypt payload using RSA private key
- Parse and validate response data

### 2. Content Processing
- Process conditional logic rules
- Calculate derived scores and metrics
- Generate alerts based on thresholds
- Apply data transformations and filtering

### 3. HTML Generation
- Convert markdown content to HTML
- Apply CSS styling and themes
- Insert dynamic data and variables
- Generate charts and visualizations

### 4. PDF Conversion
- Launch headless Chromium browser
- Render HTML content with proper formatting
- Generate PDF with specified dimensions
- Apply watermarks and branding

### 5. Security & Delivery
- Encrypt PDF with password protection
- Store temporarily in secure location
- Return encrypted file to client
- Clean up temporary files

## Configuration & Deployment

### Environment Variables
| Variable | Default | Description |
|----------|---------|-------------|
| `PORT` | 3000 | Server listening port |
| `KEYS_FOLDER` | keys | RSA keys storage location |
| `OUTPUTS_FOLDER` | os.tmpdir() | Temporary PDF output folder |
| `AWS_KMS_KEY_ID` | null | AWS KMS key for password encryption |
| `AWS_REGION` | us-east-1 | AWS region for KMS |
| `LAUNCHDARKLY_CLIENT_ID` | env-key | Feature flag service key |
| `BUILD_VERSION` | null | Application version identifier |

### Security Setup
```bash
# Generate RSA key pair
openssl genpkey -algorithm rsa -pkeyopt rsa_keygen_bits:4096 -out private.pem
openssl rsa -in private.pem -pubout -out public

# Create password database
sqlite3 passwords "VACUUM;"
```

### Docker Deployment
```bash
# Build image
docker build -t mindlogger-report-server:latest .

# Run container
docker run -d \
  -v "./keys:/app/keys" \
  -p "3000:3000" \
  --name mindlogger-report-server \
  mindlogger-report-server:latest
```

## Performance & Scalability

### Optimization Features
- **Headless Browser Pool**: Reuse Chromium instances
- **Memory Management**: Automatic cleanup of temporary files
- **Concurrent Processing**: Handle multiple report generations
- **Caching**: Cache processed templates and assets
- **Compression**: Optimize PDF file sizes

### Monitoring & Observability
- **DataDog Integration**: Performance metrics and tracing
- **Winston Logging**: Structured application logging
- **Health Checks**: Kubernetes-ready health endpoints
- **Error Tracking**: Comprehensive error reporting
- **Performance Metrics**: Report generation timing

## Integration Points

### Backend API Integration
- **Secure Communication**: Encrypted data exchange
- **Authentication**: JWT token validation
- **Data Formats**: Standardized payload structure
- **Error Handling**: Graceful error responses

### AWS Services
- **KMS**: Key management for password encryption
- **S3**: Optional file storage for large reports
- **CloudWatch**: Monitoring and alerting
- **IAM**: Service authentication and permissions

### Feature Management
- **LaunchDarkly**: Feature flag management
- **A/B Testing**: Report format variations
- **Gradual Rollouts**: Safe feature deployment
- **Environment Targeting**: Environment-specific features

## Data Flow Architecture

```mermaid
graph TD
    subgraph "MindLogger Report Server"
        A[Express API] --> B[Request Validation]
        B --> C[Payload Decryption]
        C --> D[Data Processing]
        
        subgraph "Report Generation"
            E[Conditional Logic]
            F[Score Calculation]
            G[Alert Processing]
            H[HTML Generation]
        end
        
        subgraph "PDF Pipeline"
            I[Puppeteer Browser]
            J[HTML to PDF]
            K[PDF Processing]
            L[Encryption]
        end
        
        D --> E
        E --> F
        F --> G
        G --> H
        H --> I
        I --> J
        J --> K
        K --> L
        L --> M[Response Delivery]
    end
    
    subgraph "External Services"
        N[AWS KMS]
        O[LaunchDarkly]
        P[DataDog]
    end
    
    subgraph "Storage"
        Q[(SQLite Database)]
        R[File System]
        S[RSA Keys]
    end
    
    C --> N
    A --> O
    A --> P
    D --> Q
    L --> R
    C --> S
    
    subgraph "Client Integration"
        T[Backend API]
        U[Admin Panel]
        V[Email Service]
    end
    
    T --> A
    M --> U
    M --> V
    
    style A fill:#e1f5fe
    style D fill:#f3e5f5
    style J fill:#e8f5e8
    style N fill:#fff3e0
```

This specialized report server provides the MindLogger ecosystem with powerful, secure, and scalable PDF report generation capabilities, enabling researchers and clinicians to generate comprehensive assessment reports with advanced data visualization and analysis features.

## Security Considerations

### Data Protection
- **End-to-End Encryption**: All data encrypted in transit and at rest
- **Temporary Storage**: Secure cleanup of temporary files
- **Access Controls**: Restricted access to sensitive operations
- **Key Management**: Secure handling of encryption keys
- **Audit Logging**: Complete audit trail of operations

### Compliance Features
- **HIPAA Compliance**: Healthcare data protection standards
- **Data Anonymization**: Remove personally identifiable information
- **Retention Policies**: Configurable data retention
- **Access Logging**: Track all data access operations
- **Encryption Standards**: Industry-standard encryption algorithms
