## 1. Write ARCHITECTURE.md

- [ ] 1.1 Create `/ARCHITECTURE.md` at repo root with sections: Overview, Topology Diagram (ASCII), Service-to-AWS mapping table, How AWS Copilot works (what it generates under the hood), Cost breakdown table, Bootstrap runbook, Ongoing ops, Upgrade paths.
- [ ] 1.2 Include comparison table: **AWS Copilot vs Terraform vs CDK** — what we picked, why, and when you'd switch.
- [ ] 1.3 Include the exact AWS services list with their monthly cost target: RDS t4g.micro, ElastiCache t4g.micro, ECS Fargate (3 services + RabbitMQ), ALB, NAT Gateway, S3 (5 buckets), CloudFront (3 distributions), Route 53, ACM, SES, ECR, Secrets Manager, CloudWatch Logs.
- [ ] 1.4 Add sequence diagram (ASCII) showing: browser → CloudFront → S3 (static) and browser → CloudFront cache bypass → API via Route 53 → ALB → Fargate `api` → RDS/Redis/RabbitMQ/S3.

## 2. AWS account bootstrap (manual, one-time)

- [ ] 2.1 Create a dedicated IAM user `amaru-admin` with AdministratorAccess for bootstrap; enable MFA on root and the IAM user. Document in ARCHITECTURE.md.
- [ ] 2.2 Enable AWS Cost Explorer and create billing alarms at $120 and $180 monthly thresholds.
- [ ] 2.3 Collect from user: domain name, notification email, AWS account ID. Record in `.env.deploy` (gitignored) or a local note.
- [ ] 2.4 Create Route 53 hosted zone for `<domain>`. User updates NS records at external registrar and verifies with `dig NS <domain>` pointing at Route 53 nameservers.
- [ ] 2.5 Request ACM certificate in **us-east-1** for `<domain>` + `*.<domain>` via DNS validation. Route 53 auto-creates validation records. Wait for ISSUED.
- [ ] 2.6 Create SES identity for `<domain>`; verify DKIM records (auto-created in Route 53). Request production access (out of sandbox) — takes 24-48h.
- [ ] 2.7 Create ECR repository `amaru-backend`.
- [ ] 2.8 Create GitHub OIDC identity provider in IAM. Create `amaru-github-deploy` IAM role with trust policy for the repo; attach policies for ECR push, S3 sync, CloudFront invalidation, ECS update, CloudFormation, Copilot.

## 3. Shared infrastructure (CloudFormation stack `amaru-core`)

- [ ] 3.1 Create `deploy/cloudformation/amaru-core.yml` defining: VPC (10.0.0.0/16), 2 public + 2 private subnets across 2 AZs, 1 NAT Gateway, IGW, route tables, VPC endpoints for S3 and ECR.
- [ ] 3.2 Add to the same stack: RDS Postgres (db.t4g.micro, 20 GB, single-AZ, Postgres 15), subnet group, parameter group, security group (5432 from Fargate SG only).
- [ ] 3.3 Add ElastiCache Redis (cache.t4g.micro, single node, Redis 7), subnet group, security group (6379 from Fargate SG only).
- [ ] 3.4 Add S3 buckets: `amaru-prod-media`, `amaru-prod-answer`, `amaru-prod-operations`, all versioned, private, default encryption.
- [ ] 3.5 Add Secrets Manager secret `amaru/prod/backend` with placeholder JSON (keys: `DATABASE__PASSWORD_BACKEND_USER`, `RABBITMQ__PASSWORD`, `AUTHENTICATION__ACCESS_TOKEN__SECRET_KEY`, `AUTHENTICATION__REFRESH_TOKEN__SECRET_KEY`, `SECRETS__SECRET_KEY`, `MAILING__MAIL__PASSWORD`).
- [ ] 3.6 Add frontend S3 buckets: `amaru-prod-landing`, `amaru-prod-web`, `amaru-prod-admin` — private, versioned, no public access.
- [ ] 3.7 Add 3 CloudFront distributions (landing/web/admin) with OAC, custom error responses mapping 403/404 → `/index.html` 200, ACM cert, aliases `<domain>`/`app.<domain>`/`admin.<domain>`.
- [ ] 3.8 Add Route 53 ALIAS records for `<domain>`, `app.<domain>`, `admin.<domain>` pointing at the 3 CloudFront distributions.
- [ ] 3.9 Deploy stack: `aws cloudformation deploy --template-file deploy/cloudformation/amaru-core.yml --stack-name amaru-core --capabilities CAPABILITY_NAMED_IAM`. Record outputs (VPC ID, subnet IDs, SG IDs, RDS endpoint, Redis endpoint).

## 4. Configure Copilot for single-account prod

- [ ] 4.1 Update `amaru-backend/copilot/*/manifest.yml` to reference the user's AWS account + prod environment. Replace `cmiml-feature-*` secret paths with `amaru/prod/backend`. Replace hardcoded `cmiml-feature-*.rds.amazonaws.com` hosts with references to the CloudFormation stack outputs.
- [ ] 4.2 Create `amaru-backend/copilot/environments/prod/manifest.yml` referencing the VPC, subnets, and SGs from step 3.9.
- [ ] 4.3 Run `copilot app init amaru` from `amaru-backend/`.
- [ ] 4.4 Run `copilot env init --name prod --profile default --default-config` then `copilot env deploy --name prod`.
- [ ] 4.5 Populate Secrets Manager values (real DB password from RDS, generated token keys via `openssl rand -hex 32`, SES SMTP credentials).

## 5. Deploy backend services

- [ ] 5.1 Build and push first image: `docker build -t amaru-backend ./amaru-backend && docker tag ... && docker push` to ECR.
- [ ] 5.2 Add a Copilot service manifest for RabbitMQ (Backend Service type, port 5672, 0.25 vCPU, 0.5 GB, service connect enabled for in-cluster DNS).
- [ ] 5.3 Deploy in order: `copilot svc deploy --name rabbitmq --env prod`, then `api`, then `worker`, then `scheduler`.
- [ ] 5.4 Run migrations via one-shot task: `copilot task run --image <ECR URI> --command "alembic upgrade head" --env-vars-file .env.prod`.
- [ ] 5.5 Verify: `curl https://api.<domain>/liveness` returns 200. `curl https://api.<domain>/readiness` returns 200.

## 6. Deploy frontend apps

- [ ] 6.1 Create production `.env.production` files for each frontend app with `VITE_API_HOST=https://api.<domain>/` (web), `VITE_ADMIN_PANEL_HOST=https://admin.<domain>/` (web), `REACT_APP_API_DOMAIN=https://api.<domain>` (admin), `REACT_APP_WEB_URI=https://app.<domain>` (admin).
- [ ] 6.2 Build and deploy landing: `cd amaru-frontend/apps/landing && yarn build && aws s3 sync dist/ s3://amaru-prod-landing && aws cloudfront create-invalidation --distribution-id <ID> --paths "/*"`.
- [ ] 6.3 Same for web: build → sync to `amaru-prod-web` → invalidate.
- [ ] 6.4 Same for admin: build → sync to `amaru-prod-admin` → invalidate.
- [ ] 6.5 Smoke test all four URLs: `https://<domain>`, `https://app.<domain>`, `https://admin.<domain>`, `https://api.<domain>/liveness`. All return 200.

## 7. CI/CD workflows

- [ ] 7.1 Create `.github/workflows/deploy-backend.yml`: triggers on `workflow_dispatch`; steps: checkout, configure OIDC, build image, push to ECR, run migrations task, `copilot svc deploy` for all 3 services.
- [ ] 7.2 Create `.github/workflows/deploy-landing.yml`: `workflow_dispatch`; yarn install → yarn build → aws s3 sync → CloudFront invalidate.
- [ ] 7.3 Create `.github/workflows/deploy-web.yml` same pattern.
- [ ] 7.4 Create `.github/workflows/deploy-admin.yml` same pattern.
- [ ] 7.5 Test each workflow by triggering manually and verifying deploy.

## 8. End-to-end verification against prod

- [ ] 8.1 On `https://app.<domain>/signup`, register a new user.
- [ ] 8.2 On `https://admin.<domain>`, log in with the seeded owner user, create an applet with one activity.
- [ ] 8.3 On `https://app.<domain>`, complete the activity and submit responses.
- [ ] 8.4 Back on admin, verify submitted response is visible.
- [ ] 8.5 Check CloudWatch Logs for each service — no unhandled errors. Check CloudWatch metrics — CPU/memory within normal range.
- [ ] 8.6 Check SES sending stats — delivery of signup emails succeeded.

## 9. Documentation and close-out

- [ ] 9.1 Update `ARCHITECTURE.md` with actual deployed resource IDs (RDS endpoint, CloudFront distribution IDs, etc.) — either inline or via a separate `deploy/STATE.md` that's gitignored.
- [ ] 9.2 Document rollback procedures for each service type (backend: Copilot svc rollback; frontend: re-sync previous dist/).
- [ ] 9.3 Add operational runbook section: how to view logs, how to connect to RDS via bastion or SSM, how to rotate secrets.
- [ ] 9.4 Run `openspec status --change deploy-to-aws-copilot` and confirm all artifacts are done.
- [ ] 9.5 Archive the change via `/opsx:archive deploy-to-aws-copilot`.
