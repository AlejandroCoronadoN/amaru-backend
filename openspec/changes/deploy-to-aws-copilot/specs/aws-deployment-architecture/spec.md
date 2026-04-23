## ADDED Requirements

### Requirement: ARCHITECTURE.md documents the deployment topology
The repository SHALL contain an `ARCHITECTURE.md` at the root that explains the AWS deployment architecture, the service-to-AWS-resource mapping, the IaC choice, and a cost breakdown.

#### Scenario: Reader learns what runs where
- **WHEN** a new contributor reads `ARCHITECTURE.md`
- **THEN** they can identify which AWS service hosts the backend, where static frontends live, and how data flows from browser → CloudFront → ALB → Fargate → RDS

#### Scenario: Reader understands Copilot
- **WHEN** a reader asks "what does AWS Copilot actually do here?"
- **THEN** `ARCHITECTURE.md` explains that Copilot generates CloudFormation, manages ECS task definitions, and abstracts the boilerplate of ALB + service discovery

### Requirement: ARCHITECTURE.md documents cost model
The document SHALL include a line-item cost table for the production stack showing monthly cost per AWS service and a target total.

#### Scenario: Budget verification
- **WHEN** the owner reviews AWS monthly bills
- **THEN** they can compare actual line items against the cost table in `ARCHITECTURE.md`

### Requirement: ARCHITECTURE.md documents bootstrap runbook
The document SHALL list the one-time bootstrap steps required before the CI/CD pipeline can deploy.

#### Scenario: Fresh AWS account setup
- **WHEN** a new operator runs the bootstrap steps in order
- **THEN** they end with: Route 53 hosted zone created, ACM cert issued, SES identity verified, ECR repo created, GitHub OIDC role configured, ready to run the first `copilot env deploy`
