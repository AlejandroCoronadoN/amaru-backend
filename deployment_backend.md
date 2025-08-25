# MindLogger Backend - AWS Deployment Guide

## 🚨 **IMPORTANT: Safe Deployment to New AWS Account**

This guide is designed to deploy the MindLogger backend to a **completely new AWS account** without affecting any existing production environments. We will:

- ✅ Use a new AWS account with fresh resources
- ✅ Create new VPC, subnets, and security groups
- ✅ Deploy to new ECS clusters and RDS instances
- ✅ Use new S3 buckets and ElastiCache clusters
- ✅ Avoid any hardcoded production references

## 🎯 **Deployment Overview**

### **What We're Deploying**
- **FastAPI Backend Service** - Core API server
- **PostgreSQL Database** - Primary data store
- **Redis Cache** - Session and caching layer
- **RabbitMQ** - Message queue for background tasks
- **S3 Storage** - File and media storage
- **Load Balancer** - Application load balancer

### **What We're NOT Touching**
- ❌ Existing production environments
- ❌ Production databases or storage
- ❌ Production VPCs or networking
- ❌ Production IAM roles or policies

## 🔧 **Prerequisites & Setup**

### **1. AWS Account Setup**
```bash
# Create a NEW AWS account (not the existing production one)
# This ensures complete isolation from production

# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Verify installation
aws --version
```

### **2. AWS Profile Configuration**
```bash
# Create a new profile for your deployment
aws configure --profile mindlogger-deployment

# Enter your NEW AWS account credentials:
# AWS Access Key ID: [YOUR_NEW_ACCOUNT_ACCESS_KEY]
# AWS Secret Access Key: [YOUR_NEW_ACCOUNT_SECRET_KEY]
# Default region name: us-east-1
# Default output format: json

# Verify the profile
aws sts get-caller-identity --profile mindlogger-deployment
```

### **3. Install Required Tools**
```bash
# Install Copilot CLI
curl -Lo copilot https://github.com/aws/copilot-cli/releases/latest/download/copilot-linux
chmod +x copilot
sudo mv copilot /usr/local/bin/copilot

# Verify installation
copilot --version

# Install Docker (if not already installed)
sudo apt-get update
sudo apt-get install docker.io docker-compose
sudo usermod -aG docker $USER
```

## 🏗️ **Step-by-Step Deployment**

### **Step 1: Create New Environment**

```bash
# Navigate to the backend repository
cd mindlogger-backend-refactor

# Create a new environment (this will create new VPC, subnets, etc.)
copilot env init \
  --name dev \
  --profile mindlogger-deployment \
  --region us-east-1 \
  --app mindlogger-backend-new

# This will create:
# - New VPC with CIDR 10.0.0.0/16
# - New public and private subnets
# - New security groups
# - New ECS cluster
# - New CloudWatch log groups
```

### **Step 2: Configure Environment Variables**

Create a new environment configuration file:

```bash
# Create environment-specific configuration
mkdir -p copilot/environments/dev
```

```yaml
# copilot/environments/dev/manifest.yml
name: dev
type: Environment

# Use new VPC (created automatically)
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

### **Step 3: Create New Service Manifest**

Create a new service manifest that doesn't reference existing production resources:

```yaml
# copilot/mindlogger-backend-new/manifest.yml
name: mindlogger-backend-new
type: Load Balanced Web Service

http:
  path: '/'
  healthcheck:
    path: '/health'
    port: 8000
  port: 8000

image:
  build:
    dockerfile: compose/fastapi/Dockerfile
    target: fargate
    context: .
    args:
      PIPENV_EXTRA_ARGS: --dev
  port: 8000

entrypoint: /fastapi-entrypoint
command: /start-backend

cpu: 512
memory: 1024
count: 1
platform: linux/x86_64
exec: true

network:
  connect: false
  vpc:
    placement: private

storage:
  readonly_fs: false
  ephemeral: 20

variables:
  # Database - NEW RDS instance
  DATABASE__HOST: ${COPILOT_ENVIRONMENT_NAME}-db.${COPILOT_ENVIRONMENT_NAME}.${COPILOT_APPLICATION_NAME}.local
  DATABASE__PORT: 5432
  DATABASE__USER: mindlogger_user
  DATABASE__DB: mindlogger_${COPILOT_ENVIRONMENT_NAME}
  
  # Redis - NEW ElastiCache instance
  REDIS__HOST: ${COPILOT_ENVIRONMENT_NAME}-redis.${COPILOT_ENVIRONMENT_NAME}.${COPILOT_APPLICATION_NAME}.local
  REDIS__PORT: 6379
  REDIS__DB: 0
  
  # RabbitMQ - NEW instance
  RABBITMQ__HOST: ${COPILOT_ENVIRONMENT_NAME}-rabbitmq.${COPILOT_ENVIRONMENT_NAME}.${COPILOT_APPLICATION_NAME}.local
  RABBITMQ__PORT: 5672
  RABBITMQ__USER: mindlogger_user
  
  # Application settings
  ENV: ${COPILOT_ENVIRONMENT_NAME}
  CORS__ALLOW_ORIGINS: "*"
  CORS__ALLOW_CREDENTIALS: true
  CORS__ALLOW_METHODS: "*"
  CORS__ALLOW_HEADERS: "*"
  
  # Authentication
  AUTHENTICATION__ACCESS_TOKEN__EXPIRATION: 30
  AUTHENTICATION__REFRESH_TOKEN__EXPIRATION: 540
  AUTHENTICATION__ALGORITHM: "HS256"
  AUTHENTICATION__TOKEN_TYPE: "Bearer"
  
  # Logging
  LOG_JSON_FORMAT: true

secrets:
  DATABASE__PASSWORD:
    secretsmanager: "mindlogger-${COPILOT_ENVIRONMENT_NAME}:DATABASE_PASSWORD::"
  AUTHENTICATION__ACCESS_TOKEN__SECRET_KEY:
    secretsmanager: "mindlogger-${COPILOT_ENVIRONMENT_NAME}:JWT_ACCESS_SECRET::"
  AUTHENTICATION__REFRESH_TOKEN__SECRET_KEY:
    secretsmanager: "mindlogger-${COPILOT_ENVIRONMENT_NAME}:JWT_REFRESH_SECRET::"
  SECRETS__SECRET_KEY:
    secretsmanager: "mindlogger-${COPILOT_ENVIRONMENT_NAME}:APP_SECRET_KEY::"

# Addons for database and cache
addons:
  - name: database
    type: Aurora-PostgreSQL
    parameters:
      Engine: aurora-postgresql
      DBClusterParameterGroupFamily: aurora-postgresql14
      EngineMode: provisioned
      EngineVersion: 14.9
      DatabaseName: mindlogger_${COPILOT_ENVIRONMENT_NAME}
      MasterUsername: mindlogger_user
      MasterUserPassword: !Ref DatabasePassword
      VpcSecurityGroupIds: !GetAtt VPCStack.Outputs.VpcDefaultSecurityGroup
      SubnetIds: !Split ",", !GetAtt VPCStack.Outputs.PrivateSubnets
      BackupRetentionPeriod: 7
      DeletionProtection: false
      EnableCloudwatchLogsExports: ["postgresql"]
      ServerlessV2ScalingConfiguration:
        MinCapacity: 0.5
        MaxCapacity: 1.0

  - name: redis
    type: ElastiCache
    parameters:
      Engine: redis
      CacheNodeType: cache.t3.micro
      NumCacheNodes: 1
      VpcSecurityGroupIds: !GetAtt VPCStack.Outputs.VpcDefaultSecurityGroup
      SubnetIds: !Split ",", !GetAtt VPCStack.Outputs.PrivateSubnets
      EngineVersion: 7.0
      Port: 6379
      AutomaticFailoverEnabled: false
      MultiAZEnabled: false
      DeletionProtection: false

  - name: rabbitmq
    type: Custom
    parameters:
      Image: rabbitmq:3-management
      Port: 5672
      ManagementPort: 15672
      VpcSecurityGroupIds: !GetAtt VPCStack.Outputs.VpcDefaultSecurityGroup
      SubnetIds: !Split ",", !GetAtt VPCStack.Outputs.PrivateSubnets
      Environment:
        - RABBITMQ_DEFAULT_USER=mindlogger_user
        - RABBITMQ_DEFAULT_PASS=!Ref RabbitMQPassword
      HealthCheck:
        Command: ["CMD", "rabbitmq-diagnostics", "ping"]
        Interval: 30
        Timeout: 10
        Retries: 3

# IAM permissions
permissions:
  - Effect: Allow
    Action:
      - s3:GetObject
      - s3:PutObject
      - s3:DeleteObject
      - s3:ListBucket
    Resource:
      - !Sub "arn:aws:s3:::mindlogger-${COPILOT_ENVIRONMENT_NAME}-*"
      - !Sub "arn:aws:s3:::mindlogger-${COPILOT_ENVIRONMENT_NAME}-*/*"
  
  - Effect: Allow
    Action:
      - secretsmanager:GetSecretValue
    Resource:
      - !Sub "arn:aws:secretsmanager:${AWS::Region}:${AWS::AccountId}:secret:mindlogger-${COPILOT_ENVIRONMENT_NAME}-*"

# Logging configuration
logging:
  destination:
    Name: "cloudwatch"
    LogGroup: "/copilot/mindlogger-backend-new"
    LogStreamPrefix: "mindlogger-backend-new"
  enableMetadata: true
```

### **Step 4: Create Secrets in AWS Secrets Manager**

```bash
# Set your AWS profile
export AWS_PROFILE=mindlogger-deployment
export AWS_REGION=us-east-1

# Create database password
aws secretsmanager create-secret \
  --name "mindlogger-dev/DATABASE_PASSWORD" \
  --description "Database password for dev environment" \
  --secret-string "YourSecurePassword123!" \
  --region us-east-1

# Create JWT access token secret
aws secretsmanager create-secret \
  --name "mindlogger-dev/JWT_ACCESS_SECRET" \
  --description "JWT access token secret" \
  --secret-string "your-super-secure-jwt-access-secret-key-here" \
  --region us-east-1

# Create JWT refresh token secret
aws secretsmanager create-secret \
  --name "mindlogger-dev/JWT_REFRESH_SECRET" \
  --description "JWT refresh token secret" \
  --secret-string "your-super-secure-jwt-refresh-secret-key-here" \
  --region us-east-1

# Create app secret key
aws secretsmanager create-secret \
  --name "mindlogger-dev/APP_SECRET_KEY" \
  --description "Application secret key" \
  --secret-string "your-super-secure-app-secret-key-here" \
  --region us-east-1

# Create RabbitMQ password
aws secretsmanager create-secret \
  --name "mindlogger-dev/RABBITMQ_PASSWORD" \
  --description "RabbitMQ password" \
  --secret-string "YourSecureRabbitMQPassword123!" \
  --region us-east-1
```

### **Step 5: Create S3 Buckets**

```bash
# Create S3 buckets for your new environment
aws s3 mb s3://mindlogger-dev-media --region us-east-1
aws s3 mb s3://mindlogger-dev-answers --region us-east-1
aws s3 mb s3://mindlogger-dev-operations --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket mindlogger-dev-media \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-versioning \
  --bucket mindlogger-dev-answers \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-versioning \
  --bucket mindlogger-dev-operations \
  --versioning-configuration Status=Enabled

# Set bucket policies for security
cat > bucket-policy.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyUnencryptedObjectUploads",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:PutObject",
      "Resource": "arn:aws:s3:::mindlogger-dev-*/*",
      "Condition": {
        "StringNotEquals": {
          "s3:x-amz-server-side-encryption": "AES256"
        }
      }
    }
  ]
}
EOF

# Apply policies
aws s3api put-bucket-policy \
  --bucket mindlogger-dev-media \
  --policy file://bucket-policy.json

aws s3api put-bucket-policy \
  --bucket mindlogger-dev-answers \
  --policy file://bucket-policy.json

aws s3api put-bucket-policy \
  --bucket mindlogger-dev-operations \
  --policy file://bucket-policy.json
```

### **Step 6: Deploy the Service**

```bash
# Deploy the service to your new environment
copilot deploy \
  --name mindlogger-backend-new \
  --env dev \
  --profile mindlogger-deployment

# This will:
# 1. Create the ECS cluster
# 2. Deploy the database (Aurora PostgreSQL)
# 3. Deploy Redis cache
# 4. Deploy RabbitMQ
# 5. Deploy your FastAPI service
# 6. Create the load balancer
# 7. Set up all networking and security groups
```

### **Step 7: Verify Deployment**

```bash
# Check service status
copilot svc status --name mindlogger-backend-new --env dev

# Check service logs
copilot svc logs --name mindlogger-backend-new --env dev

# Get service URL
copilot svc show --name mindlogger-backend-new --env dev

# Test the health endpoint
curl https://your-load-balancer-url/health
```

## 🔐 **Security Configuration**

### **IAM Roles and Policies**

The deployment will automatically create necessary IAM roles. Verify they're created correctly:

```bash
# List IAM roles created by Copilot
aws iam list-roles --profile mindlogger-deployment | grep mindlogger

# Check the task execution role
aws iam get-role --role-name Copilot-mindlogger-backend-new-ExecutionRole-XXXXXXXXX --profile mindlogger-deployment

# Check the task role
aws iam get-role --role-name Copilot-mindlogger-backend-new-TaskRole-XXXXXXXXX --profile mindlogger-deployment
```

### **Security Groups**

Verify security groups are properly configured:

```bash
# List security groups
aws ec2 describe-security-groups \
  --filters "Name=group-name,Values=*mindlogger*" \
  --profile mindlogger-deployment

# Security groups should allow:
# - Port 8000 from ALB to ECS tasks
# - Port 5432 from ECS to RDS
# - Port 6379 from ECS to Redis
# - Port 5672 from ECS to RabbitMQ
```

## 📊 **Monitoring and Observability**

### **CloudWatch Setup**

```bash
# Create custom CloudWatch dashboard
aws cloudwatch put-dashboard \
  --dashboard-name "MindLogger-Dev-Dashboard" \
  --dashboard-body file://monitoring/dashboard.json \
  --profile mindlogger-deployment \
  --region us-east-1
```

### **Dashboard Configuration**

```json
{
  "widgets": [
    {
      "type": "metric",
      "properties": {
        "metrics": [
          ["AWS/ECS", "CPUUtilization", "ServiceName", "mindlogger-backend-new", "ClusterName", "mindlogger-backend-new-dev"],
          [".", "MemoryUtilization", ".", ".", ".", "."]
        ],
        "period": 300,
        "stat": "Average",
        "region": "us-east-1",
        "title": "ECS Service Metrics"
      }
    },
    {
      "type": "metric",
      "properties": {
        "metrics": [
          ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", "mindlogger-dev-db"],
          [".", "DatabaseConnections", ".", "."]
        ],
        "period": 300,
        "stat": "Average",
        "region": "us-east-1",
        "title": "RDS Metrics"
      }
    }
  ]
}
```

## 🧪 **Testing Your Deployment**

### **Health Check**

```bash
# Test the health endpoint
curl -v https://your-load-balancer-url/health

# Expected response:
# {"status": "healthy", "timestamp": "2024-01-01T00:00:00Z"}
```

### **Database Connection Test**

```bash
# Test database connectivity
curl -X POST https://your-load-balancer-url/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password"}'

# This will test the full stack connectivity
```

### **API Documentation**

```bash
# Access Swagger documentation
open https://your-load-balancer-url/docs

# This should show the FastAPI interactive documentation
```

## 🚨 **Troubleshooting**

### **Common Issues**

#### **Service Not Starting**
```bash
# Check service logs
copilot svc logs --name mindlogger-backend-new --env dev

# Check service events
copilot svc events --name mindlogger-backend-new --env dev

# Check ECS task status
aws ecs describe-tasks \
  --cluster mindlogger-backend-new-dev \
  --profile mindlogger-deployment
```

#### **Database Connection Issues**
```bash
# Check RDS status
aws rds describe-db-instances \
  --db-instance-identifier mindlogger-dev-db \
  --profile mindlogger-deployment

# Check security group rules
aws ec2 describe-security-groups \
  --group-ids sg-xxxxxxxxx \
  --profile mindlogger-deployment
```

#### **Redis Connection Issues**
```bash
# Check ElastiCache status
aws elasticache describe-cache-clusters \
  --cache-cluster-id mindlogger-dev-redis \
  --profile mindlogger-deployment
```

### **Rollback Strategy**

```bash
# Rollback to previous version
copilot svc rollback --name mindlogger-backend-new --env dev

# Check deployment history
copilot svc history --name mindlogger-backend-new --env dev

# Delete the entire environment if needed
copilot env delete --name dev --profile mindlogger-deployment
```

## 🔄 **Scaling and Updates**

### **Scaling the Service**

```bash
# Scale up to 3 instances
copilot svc scale --name mindlogger-backend-new --env dev --count 3

# Scale down to 1 instance
copilot svc scale --name mindlogger-backend-new --env dev --count 1
```

### **Updating the Service**

```bash
# Deploy updates
copilot deploy --name mindlogger-backend-new --env dev

# This will create a new deployment without downtime
```

## 📋 **Pre-deployment Checklist**

### **AWS Account Setup**
- [ ] New AWS account created (not production)
- [ ] AWS CLI configured with new profile
- [ ] Copilot CLI installed
- [ ] Docker installed and running

### **Repository Setup**
- [ ] Cloned mindlogger-backend-refactor repository
- [ ] Created new environment configuration
- [ ] Created new service manifest
- [ ] Updated all environment variables

### **Secrets and Configuration**
- [ ] Database password created in Secrets Manager
- [ ] JWT secrets created in Secrets Manager
- [ ] App secret key created in Secrets Manager
- [ ] RabbitMQ password created in Secrets Manager

### **Infrastructure**
- [ ] S3 buckets created and configured
- [ ] Environment initialized with Copilot
- [ ] Service deployed successfully
- [ ] Health checks passing

## 🎯 **Post-Deployment Verification**

### **Immediate Checks**
- [ ] Service is running and healthy
- [ ] Database is accessible
- [ ] Redis cache is working
- [ ] RabbitMQ is operational
- [ ] Load balancer is responding

### **Functional Tests**
- [ ] Health endpoint responds
- [ ] API documentation accessible
- [ ] Database migrations run successfully
- [ ] Authentication endpoints work
- [ ] File upload/download works

### **Performance Tests**
- [ ] Response times under 200ms
- [ ] Database connection pool working
- [ ] Redis cache hit rate > 80%
- [ ] Load balancer distributing traffic

## 📚 **Additional Resources**

- [AWS Copilot Documentation](https://aws.github.io/copilot-cli/)
- [ECS Fargate Best Practices](https://docs.aws.amazon.com/AmazonECS/latest/userguide/fargate-best-practices.html)
- [Aurora PostgreSQL Guide](https://docs.aws.amazon.com/aurora/latest/userguide/Aurora.Overview.html)
- [ElastiCache Redis Guide](https://docs.aws.amazon.com/AmazonElastiCache/latest/red-ug/)

---

## 🎉 **Success!**

You've successfully deployed the MindLogger backend to a **completely new AWS account** without affecting any existing production environments. Your deployment includes:

- ✅ **Isolated VPC and networking**
- ✅ **Fresh database instances**
- ✅ **New cache and message queue**
- ✅ **Secure S3 storage**
- ✅ **Load balancer and auto-scaling**
- ✅ **Monitoring and logging**

The service is now running independently and ready for development and testing!

