## Why

Amaru runs fully locally via docker-compose, but to onboard real users we need production hosting. The upstream MindLogger repos ship AWS Copilot manifests and workflow files that target an enterprise-scale 7-account setup. For a solo launch targeting a few to a few dozen users at ~$100-150/month, we need a simplified single-account deployment plan that still inherits as much of the upstream Copilot work as possible.

## What Changes

- **Deployment component**: Production AWS deployment for backend, admin, web, and landing apps.
- **Backend hosting**: Deploy via AWS Copilot using the existing `copilot/` manifests in `amaru-backend/`, simplified to a single `prod` environment in a single AWS account. Three Fargate services (`api`, `worker`, `scheduler`) share one container image.
- **Backend dependencies**: Provision RDS Postgres (db.t4g.micro), ElastiCache Redis (cache.t4g.micro), RabbitMQ as an ECS Fargate sidecar service (not AWS MQ, to hit budget), three S3 buckets (media/answer/operations), Secrets Manager, SES for email.
- **Frontend hosting**: Admin and web apps deployed as static S3 + CloudFront. Landing page same pattern. Each gets a CloudFront distribution with ACM TLS cert.
- **Domain & TLS**: User's existing domain migrated to Route 53 (or DNS-validated ACM cert if keeping external DNS). One hosted zone, records for `app.<domain>` (web), `admin.<domain>` (admin), `api.<domain>` (ALB), `<domain>` (landing).
- **CI/CD**: Lightweight GitHub Actions pipeline — build Docker image → push to ECR → `copilot svc deploy`. Frontend: yarn build → `aws s3 sync` → CloudFront invalidation. Single prod environment, manual trigger for safety.
- **Documentation**: New `ARCHITECTURE.md` at repo root explaining the deployment, what Copilot does under the hood, the services involved, cost breakdown, and the path from local docker-compose to prod.

## Capabilities

### New Capabilities
- `aws-deployment-architecture`: Documentation capability — the ARCHITECTURE.md explaining services, IaC choice, cost model, and how Copilot generates CloudFormation.
- `backend-aws-deployment`: Backend runs on ECS Fargate via Copilot with RDS/ElastiCache/S3/SES backing services, fronted by an ALB with ACM TLS.
- `frontend-aws-deployment`: All three frontend apps (landing, web, admin) hosted as S3+CloudFront static sites with ACM TLS and Route 53 records.
- `aws-cicd-pipeline`: GitHub Actions workflows that build, test, and deploy each component to prod on manual trigger or push to main.

### Modified Capabilities
(none — all new)

## Impact

- **New files**: `ARCHITECTURE.md` (root), simplified `copilot/environments/prod/manifest.yml`, updated `copilot/*/manifest.yml` (single-account IDs), `.github/workflows/deploy-*.yml` (backend, landing, web, admin), Terraform or CloudFormation scripts for supporting infra Copilot doesn't create (S3 buckets for frontends, CloudFront distributions, Route 53 records, ACM cert, SES identity, Secrets Manager seed values).
- **New AWS resources**: One VPC, RDS, ElastiCache, 5 S3 buckets (3 backend + 2 frontend), 2 CloudFront distributions, 1 ALB, 1 ACM cert, 1 hosted zone, 1 ECR repo, 1 SES verified identity, ~10 Secrets Manager secrets.
- **Runtime changes**: Backend code unchanged — reads same env vars. Frontend apps get production env files pointing at `https://api.<domain>`.
- **Ops surface**: You own an AWS account with a running stack. Monthly cost ~$120-140. Upgrades go through the pipeline; rollback via ECS task-def revision or S3 version restore.
- **Non-goals**: Multi-region, disaster recovery, multi-environment (dev/staging/prod), WAF, Datadog/Sentry integration, auto-scaling policies, blue-green deployments, feature flags, LaunchDarkly. These are deferred until warranted by scale.
