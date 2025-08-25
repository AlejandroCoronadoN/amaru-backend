# MindLogger AWS Deployment Guide

## 🏗️ Current Architecture Analysis

Based on the repository analysis, MindLogger already has a **production-ready AWS infrastructure** using **AWS Copilot** for the backend service. The system is designed with:

- **Backend**: FastAPI service deployed on ECS Fargate via Copilot
- **Database**: PostgreSQL on RDS
- **Caching**: Redis on ElastiCache
- **Message Queue**: RabbitMQ (currently external)
- **Storage**: S3 buckets for media and operations
- **Monitoring**: DataDog integration
- **CI/CD**: AWS CodeBuild with ECR integration

## 🎯 Deployment Strategy

### Phase 1: Local Development & Testing
- Use Docker Compose for local development
- Test each service in isolation
- Validate inter-service communication

### Phase 2: AWS Infrastructure Deployment
- Deploy existing Copilot infrastructure
- Add missing services (Admin Panel, Web App, Report Server)
- Configure networking and security

### Phase 3: Production Optimization
- Implement auto-scaling
- Add monitoring and alerting
- Configure backup and disaster recovery

## 🐳 Local Development Setup

### Prerequisites
```bash
# Required tools
- Docker & Docker Compose
- Node.js 20+ (for frontend apps)
- Python 3.13 (for backend)
- AWS CLI configured
- Copilot CLI installed
```

### 1. Backend Service (FastAPI)
```bash
cd mindlogger-backend-refactor

# Start local services
docker-compose up -d postgres redis rabbitmq minio

# Set environment variables
cp .env.default .env
# Edit .env with local values

# Start backend service
docker-compose up app worker scheduler

# Test endpoints
curl http://localhost:8000/health
```

### 2. Report Server
```bash
cd mindlogger-report-server

# Build and run
docker build -t mindlogger-report-server .
docker run -p 3000:3000 mindlogger-report-server

# Test endpoint
curl http://localhost:3000/
```

### 3. Frontend Applications
```bash
# Admin Panel
cd mindlogger-admin
npm install
npm start

# Web App
cd mindlogger-web-refactor
yarn install
yarn dev

# Mobile App (iOS/Android)
cd mindlogger-app-refactor
npm install
npx react-native run-ios  # or run-android
```

## ☁️ AWS Infrastructure Deployment

### 1. Environment Setup

#### Install Copilot CLI
```bash
# macOS
brew install aws/tap/copilot-cli

# Linux
curl -Lo copilot https://github.com/aws/copilot-cli/releases/latest/download/copilot-linux
chmod +x copilot
sudo mv copilot /usr/local/bin/copilot
```

#### Configure AWS Profile
```bash
# Use the metalab profile as specified in user rules
export AWS_PROFILE=metalab
export AWS_REGION=us-east-1

# Verify configuration
aws sts get-caller-identity
```

### 2. Deploy Existing Backend Infrastructure

The backend already has Copilot configuration. Deploy it:

```bash
cd mindlogger-backend-refactor

# Deploy to feature environment
copilot deploy --name mindlogger-backend --env feature

# Verify deployment
copilot svc status --name mindlogger-backend --env feature
```

### 3. Create New Service Manifests

#### Admin Panel Service
```yaml
# mindlogger-admin/copilot/mindlogger-admin/manifest.yml
name: mindlogger-admin
type: Load Balanced Web Service

http:
  path: '/'
  healthcheck:
    path: '/'
    port: 3000
  port: 3000

image:
  build:
    dockerfile: Dockerfile
    context: .
  port: 3000

cpu: 256
memory: 512
count: 1

variables:
  REACT_APP_API_URL: ${COPILOT_SERVICE_DISCOVERY_ENDPOINT}
  REACT_APP_ENVIRONMENT: ${COPILOT_ENVIRONMENT_NAME}

secrets:
  REACT_APP_API_KEY:
    secretsmanager: "mindlogger-${COPILOT_ENVIRONMENT_NAME}:ADMIN_API_KEY::"
```

#### Web App Service
```yaml
# mindlogger-web-refactor/copilot/mindlogger-web/manifest.yml
name: mindlogger-web
type: Load Balanced Web Service

http:
  path: '/'
  healthcheck:
    path: '/'
    port: 3000
  port: 3000

image:
  build:
    dockerfile: Dockerfile
    context: .
  port: 3000

cpu: 256
memory: 512
count: 1

variables:
  VITE_API_URL: ${COPILOT_SERVICE_DISCOVERY_ENDPOINT}
  VITE_ENVIRONMENT: ${COPILOT_ENVIRONMENT_NAME}
```

#### Report Server Service
```yaml
# mindlogger-report-server/copilot/mindlogger-report/manifest.yml
name: mindlogger-report
type: Load Balanced Web Service

http:
  path: '/'
  healthcheck:
    path: '/liveness'
    port: 3000
  port: 3000

image:
  build:
    dockerfile: Dockerfile
    context: .
  port: 3000

cpu: 512
memory: 1024
count: 1

variables:
  PORT: 3000
  NODE_ENV: production

secrets:
  RSA_PRIVATE_KEY:
    secretsmanager: "mindlogger-${COPILOT_ENVIRONMENT_NAME}:RSA_PRIVATE_KEY::"
  RSA_PUBLIC_KEY:
    secretsmanager: "mindlogger-${COPILOT_ENVIRONMENT_NAME}:RSA_PUBLIC_KEY::"
```

### 4. Create Environment Manifests

#### Development Environment
```yaml
# copilot/environments/dev/manifest.yml
name: dev
type: Environment

network:
  vpc:
    cidr: 10.0.0.0/16
    subnets:
      public:
        - cidr: 10.0.0.0/24
        - cidr: 10.0.1.0/24
      private:
        - cidr: 10.0.2.0/24
        - cidr: 10.0.3.0/24

observability:
  container_insights: true
```

#### Production Environment
```yaml
# copilot/environments/prod/manifest.yml
name: prod
type: Environment

network:
  vpc:
    cidr: 10.1.0.0/16
    subnets:
      public:
        - cidr: 10.1.0.0/24
        - cidr: 10.1.1.0/24
      private:
        - cidr: 10.1.2.0/24
        - cidr: 10.1.3.0/24

observability:
  container_insights: true
```

### 5. Deploy All Services

```bash
# Create environments
copilot env init --name dev --profile metalab --region us-east-1
copilot env init --name prod --profile metalab --region us-east-1

# Deploy backend (already exists)
copilot deploy --name mindlogger-backend --env dev
copilot deploy --name mindlogger-backend --env prod

# Deploy admin panel
cd mindlogger-admin
copilot deploy --name mindlogger-admin --env dev
copilot deploy --name mindlogger-admin --env prod

# Deploy web app
cd mindlogger-web-refactor
copilot deploy --name mindlogger-web --env dev
copilot deploy --name mindlogger-web --env prod

# Deploy report server
cd mindlogger-report-server
copilot deploy --name mindlogger-report --env dev
copilot deploy --name mindlogger-report --env prod
```

## 🔧 Infrastructure as Code (CDK Alternative)

If you prefer CDK over Copilot, here's the equivalent infrastructure:

### CDK Stack Structure
```typescript
// infrastructure/lib/mindlogger-stack.ts
import * as cdk from 'aws-cdk-lib';
import * as ecs from 'aws-cdk-lib/aws-ecs';
import * as ec2 from 'aws-cdk-lib/aws-ec2';
import * as rds from 'aws-cdk-lib/aws-rds';
import * as elasticache from 'aws-cdk-lib/aws-elasticache';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as elbv2 from 'aws-cdk-lib/aws-elasticloadbalancingv2';

export class MindLoggerStack extends cdk.Stack {
  constructor(scope: cdk.App, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    // VPC
    const vpc = new ec2.Vpc(this, 'MindLoggerVPC', {
      maxAzs: 2,
      natGateways: 1,
    });

    // ECS Cluster
    const cluster = new ecs.Cluster(this, 'MindLoggerCluster', {
      vpc,
      containerInsights: true,
    });

    // Database
    const database = new rds.DatabaseInstance(this, 'MindLoggerDatabase', {
      engine: rds.DatabaseInstanceEngine.postgres({
        version: rds.PostgresEngineVersion.VER_14,
      }),
      instanceType: ec2.InstanceType.of(ec2.InstanceClass.T3, ec2.InstanceSize.MICRO),
      vpc,
      databaseName: 'mindlogger',
      credentials: rds.Credentials.fromGeneratedSecret('postgres'),
    });

    // Redis Cache
    const redis = new elasticache.CfnCacheCluster(this, 'MindLoggerRedis', {
      engine: 'redis',
      cacheNodeType: 'cache.t3.micro',
      numCacheNodes: 1,
      vpcSecurityGroupIds: [vpc.privateSubnets[0].securityGroup?.securityGroupId!],
    });

    // S3 Buckets
    const mediaBucket = new s3.Bucket(this, 'MindLoggerMedia', {
      versioned: true,
      encryption: s3.BucketEncryption.S3_MANAGED,
    });

    // Load Balancer
    const lb = new elbv2.ApplicationLoadBalancer(this, 'MindLoggerALB', {
      vpc,
      internetFacing: true,
    });

    // ECS Services
    const backendService = new ecs.FargateService(this, 'BackendService', {
      cluster,
      taskDefinition: this.createBackendTaskDefinition(cluster),
      desiredCount: 2,
      vpcSubnets: { subnetType: ec2.SubnetType.PRIVATE_WITH_EGRESS },
    });

    // Add services to load balancer
    lb.addTarget(backendService);
  }

  private createBackendTaskDefinition(cluster: ecs.Cluster): ecs.FargateTaskDefinition {
    const taskDef = new ecs.FargateTaskDefinition(this, 'BackendTaskDef', {
      memoryLimitMiB: 1024,
      cpu: 512,
    });

    const container = taskDef.addContainer('BackendContainer', {
      image: ecs.ContainerImage.fromAsset('../mindlogger-backend-refactor'),
      logging: ecs.LogDrivers.awsLogs({ streamPrefix: 'BackendService' }),
    });

    container.addPortMappings({
      containerPort: 8000,
      protocol: ecs.Protocol.TCP,
    });

    return taskDef;
  }
}
```

## 🚀 Deployment Commands

### Complete Deployment Workflow
```bash
#!/bin/bash
# deploy.sh

set -e

echo "🚀 Starting MindLogger deployment..."

# 1. Deploy environments
echo "📦 Creating environments..."
copilot env init --name dev --profile metalab --region us-east-1
copilot env init --name prod --profile metalab --region us-east-1

# 2. Deploy backend services
echo "🔧 Deploying backend services..."
cd mindlogger-backend-refactor
copilot deploy --name mindlogger-backend --env dev
copilot deploy --name mindlogger-backend --env prod

# 3. Deploy frontend services
echo "🎨 Deploying frontend services..."
cd ../mindlogger-admin
copilot deploy --name mindlogger-admin --env dev
copilot deploy --name mindlogger-admin --env prod

cd ../mindlogger-web-refactor
copilot deploy --name mindlogger-web --env dev
copilot deploy --name mindlogger-web --env prod

# 4. Deploy report server
echo "📊 Deploying report server..."
cd ../mindlogger-report-server
copilot deploy --name mindlogger-report --env dev
copilot deploy --name mindlogger-report --env prod

echo "✅ Deployment complete!"
```

### Environment-Specific Deployment
```bash
# Deploy to specific environment
ENV=${1:-dev}
SERVICE=${2:-all}

case $SERVICE in
  "backend")
    copilot deploy --name mindlogger-backend --env $ENV
    ;;
  "admin")
    copilot deploy --name mindlogger-admin --env $ENV
    ;;
  "web")
    copilot deploy --name mindlogger-web --env $ENV
    ;;
  "report")
    copilot deploy --name mindlogger-report --env $ENV
    ;;
  "all")
    copilot deploy --name mindlogger-backend --env $ENV
    copilot deploy --name mindlogger-admin --env $ENV
    copilot deploy --name mindlogger-web --env $ENV
    copilot deploy --name mindlogger-report --env $ENV
    ;;
esac
```

## 🔐 Security & Secrets Management

### AWS Secrets Manager Setup
```bash
# Create secrets for each environment
aws secretsmanager create-secret \
  --name "mindlogger-dev/DATABASE_PASSWORD" \
  --description "Database password for dev environment" \
  --secret-string "your-secure-password" \
  --profile metalab \
  --region us-east-1

# Create RSA key pair for report server
openssl genpkey -algorithm rsa -pkeyopt rsa_keygen_bits:4096 -out private.pem
openssl rsa -in private.pem -pubout -out public.pem

aws secretsmanager create-secret \
  --name "mindlogger-dev/RSA_PRIVATE_KEY" \
  --description "RSA private key for report server" \
  --secret-string "$(cat private.pem)" \
  --profile metalab \
  --region us-east-1
```

### IAM Roles and Policies
```yaml
# copilot/addons/mindlogger-iam.yml
Resources:
  MindLoggerTaskRole:
    Type: AWS::IAM::Role
    Properties:
      RoleName: !Sub "mindlogger-${COPILOT_ENVIRONMENT_NAME}-task-role"
      AssumeRolePolicyDocument:
        Version: '2012-10-17'
        Statement:
          - Effect: Allow
            Principal:
              Service: ecs-tasks.amazonaws.com
            Action: sts:AssumeRole
      ManagedPolicyArns:
        - arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy
      Policies:
        - PolicyName: MindLoggerServicePolicy
          PolicyDocument:
            Version: '2012-10-17'
            Statement:
              - Effect: Allow
                Action:
                  - s3:GetObject
                  - s3:PutObject
                  - s3:DeleteObject
                Resource: !Sub "arn:aws:s3:::mindlogger-${COPILOT_ENVIRONMENT_NAME}-*/*"
              - Effect: Allow
                Action:
                  - secretsmanager:GetSecretValue
                Resource: !Sub "arn:aws:secretsmanager:${AWS::Region}:${AWS::AccountId}:secret:mindlogger-${COPILOT_ENVIRONMENT_NAME}-*"
```

## 📊 Monitoring & Observability

### CloudWatch Dashboards
```bash
# Create monitoring dashboards
aws cloudwatch put-dashboard \
  --dashboard-name "MindLogger-${ENV}-Dashboard" \
  --dashboard-body file://monitoring/dashboard.json \
  --profile metalab \
  --region us-east-1
```

### DataDog Integration (Already Configured)
The existing backend already has DataDog integration. Extend to other services:

```yaml
# Add to each service manifest
sidecars:
  datadog:
    image: public.ecr.aws/datadog/agent:7
    essential: false
    variables:
      ECS_FARGATE: true
      DD_SITE: datadoghq.com
      DD_ENV: ${COPILOT_ENVIRONMENT_NAME}
      DD_VERSION: ${COPILOT_ENVIRONMENT_NAME}
      DD_LOGS_ENABLED: true
    secrets:
      DD_API_KEY:
        secretsmanager: "mindlogger-${COPILOT_ENVIRONMENT_NAME}:DD_API_KEY::"
```

## 🔄 CI/CD Pipeline

### GitHub Actions Workflow
```yaml
# .github/workflows/deploy.yml
name: Deploy to AWS

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: us-east-1
          role-to-assume: ${{ secrets.AWS_ROLE_TO_ASSUME }}
          role-session-name: GitHubActions
      
      - name: Install Copilot
        run: |
          curl -Lo copilot https://github.com/aws/copilot-cli/releases/latest/download/copilot-linux
          chmod +x copilot
          sudo mv copilot /usr/local/bin/copilot
      
      - name: Deploy to Development
        if: github.ref == 'refs/heads/develop'
        run: |
          copilot deploy --name mindlogger-backend --env dev
          copilot deploy --name mindlogger-admin --env dev
          copilot deploy --name mindlogger-web --env dev
          copilot deploy --name mindlogger-report --env dev
      
      - name: Deploy to Production
        if: github.ref == 'refs/heads/main'
        run: |
          copilot deploy --name mindlogger-backend --env prod
          copilot deploy --name mindlogger-admin --env prod
          copilot deploy --name mindlogger-web --env prod
          copilot deploy --name mindlogger-report --env prod
```

## 🧪 Testing Strategy

### Local Testing
```bash
# Test backend locally
cd mindlogger-backend-refactor
docker-compose up -d
pytest tests/

# Test frontend locally
cd mindlogger-admin
npm test

cd ../mindlogger-web-refactor
yarn test
```

### Integration Testing
```bash
# Test service communication
curl -X POST http://localhost:8000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password"}'

# Test report generation
curl -X POST http://localhost:3000/send-pdf-report \
  -H "Content-Type: application/json" \
  -d '{"payload":"encrypted_data"}'
```

## 📋 Pre-deployment Checklist

### Infrastructure
- [ ] AWS CLI configured with metalab profile
- [ ] Copilot CLI installed
- [ ] VPC and subnets configured
- [ ] Security groups configured
- [ ] IAM roles and policies created
- [ ] Secrets stored in AWS Secrets Manager

### Services
- [ ] Backend service tested locally
- [ ] Frontend services tested locally
- [ ] Report server tested locally
- [ ] Database migrations ready
- [ ] Environment variables configured

### Security
- [ ] SSL certificates configured
- [ ] Secrets rotated and secure
- [ ] Network access restricted
- [ ] Monitoring and alerting configured

## 🚨 Troubleshooting

### Common Issues
```bash
# Service not starting
copilot svc logs --name mindlogger-backend --env dev

# Check service status
copilot svc status --name mindlogger-backend --env dev

# View service events
copilot svc events --name mindlogger-backend --env dev

# Access service directly
copilot svc exec --name mindlogger-backend --env dev
```

### Rollback Strategy
```bash
# Rollback to previous version
copilot svc rollback --name mindlogger-backend --env dev

# Check deployment history
copilot svc history --name mindlogger-backend --env dev
```

## 📚 Additional Resources

- [AWS Copilot Documentation](https://aws.github.io/copilot-cli/)
- [ECS Fargate Best Practices](https://docs.aws.amazon.com/AmazonECS/latest/userguide/fargate-best-practices.html)
- [MindLogger Backend Documentation](mindlogger-backend-refactor/README.md)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

---

This deployment guide provides a comprehensive approach to deploying the MindLogger system on AWS, building upon the existing Copilot infrastructure while adding the missing frontend services and report server. The approach ensures consistency with the current architecture while providing a clear path for local development and production deployment.

