## ADDED Requirements

### Requirement: Backend runs as three ECS Fargate services via Copilot
The backend SHALL be deployed to ECS Fargate as three separate services (`api`, `worker`, `scheduler`) from a single container image, orchestrated by AWS Copilot.

#### Scenario: All three services are running
- **WHEN** the operator queries `aws ecs list-services --cluster amaru-prod`
- **THEN** the output includes service names for `api`, `worker`, and `scheduler`, each in `RUNNING` state with desired count 1

#### Scenario: Services use the same image
- **WHEN** an operator inspects the task definitions
- **THEN** all three task definitions reference the same ECR image tag and differ only in their entrypoint/command

### Requirement: Backend is fronted by an Application Load Balancer with HTTPS
The `api` service SHALL be exposed via an ALB on port 443 using an ACM certificate for `api.<domain>`, with HTTP on port 80 redirecting to HTTPS.

#### Scenario: TLS termination
- **WHEN** a client requests `https://api.<domain>/liveness`
- **THEN** TLS handshake succeeds with the ACM cert and the response has HTTP 200 with body `{"status": "ok"}` or equivalent

#### Scenario: HTTP redirects to HTTPS
- **WHEN** a client requests `http://api.<domain>/liveness`
- **THEN** the ALB returns a 301 or 308 redirect to the HTTPS URL

### Requirement: Backend connects to managed AWS data stores
The backend SHALL use RDS Postgres for primary data, ElastiCache Redis for cache, S3 buckets for object storage, and SES for outgoing email, with connection details injected via Secrets Manager.

#### Scenario: Database connectivity
- **WHEN** the backend starts
- **THEN** it reads `DATABASE__HOST`, `DATABASE__PASSWORD_BACKEND_USER` from env/secrets and successfully connects to the RDS instance

#### Scenario: Object storage writes
- **WHEN** a user uploads a file via the API
- **THEN** the object appears in the configured S3 bucket `amaru-prod-media`

### Requirement: RabbitMQ runs as a Fargate service in the same cluster
For cost reasons the deployment SHALL run RabbitMQ in-cluster as a Fargate service using the upstream `rabbitmq:3-management` image, exposed only to other services in the VPC.

#### Scenario: Queue connectivity
- **WHEN** the `worker` service starts
- **THEN** it successfully connects to `rabbitmq.<cluster-local-dns>:5672` and begins consuming tasks

#### Scenario: No public exposure
- **WHEN** a client attempts to connect to the RabbitMQ management UI from the public internet
- **THEN** the connection is refused (management port not routed by the ALB)

### Requirement: Database migrations run before service deploys
The pipeline SHALL run Alembic migrations via a one-shot ECS task before updating the long-running services.

#### Scenario: Migration succeeds before service update
- **WHEN** a deploy is triggered
- **THEN** `alembic upgrade head` runs as a one-shot ECS task to completion, and only then do the `api`/`worker`/`scheduler` services update

#### Scenario: Migration failure halts deploy
- **WHEN** the migration task exits with non-zero
- **THEN** the pipeline fails and the running services are not updated
