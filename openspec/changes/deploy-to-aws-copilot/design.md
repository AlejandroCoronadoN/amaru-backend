## Context

Amaru consists of four deployable units:
1. **Backend** (FastAPI + 3 processes: api, worker, scheduler) — shipped as one Docker image.
2. **Web** (Vite + React SPA) — static build artifact.
3. **Admin** (Vite + React SPA) — static build artifact.
4. **Landing** (Vite + React SPA) — static build artifact.

Backend requires **Postgres, Redis, RabbitMQ, S3-compatible storage, and SMTP**. Upstream ships `copilot/` manifests referencing an enterprise multi-account setup (build account + dev/test/uat/stage/prod + DR region). Our target is one AWS account, one prod environment, under $150/mo, supporting dozens of users with headroom to scale.

User has a domain registered with an external registrar (Namecheap/GoDaddy). They want all three frontends + API reachable via custom domain with HTTPS.

## Goals

1. **Reuse the upstream Copilot manifests** for the backend — don't rewrite what already works.
2. **Single prod environment** in a single AWS account.
3. **Budget target $100-150/mo** running idle with few users.
4. **HTTPS on custom domain** for all four public surfaces (landing, web, admin, API).
5. **Reproducible deploys** — GitHub Actions pipeline, no manual clicks after bootstrap.
6. **Clear path to scale** — architecture decisions don't paint us into a corner if we outgrow $150/mo.

## Non-Goals

- Multi-environment (dev/staging/prod split). Local docker-compose serves as "dev"; we deploy straight to prod.
- Multi-region or disaster recovery.
- Auto-scaling policies beyond Copilot defaults.
- Datadog, Sentry, LaunchDarkly, Mixpanel integrations (all deferred).
- Blue-green or canary deployments. Rolling updates via Copilot.
- Per-PR preview environments.

## Decisions

### Decision 1: AWS Copilot for backend, plain CloudFormation/Terraform for supporting infra
**Rationale**: Copilot excels at ECS Fargate services but doesn't manage RDS, ElastiCache, S3 (non-addon), Route 53, ACM, CloudFront, SES. The upstream pattern is to define RDS/Redis/RabbitMQ outside Copilot and feed connection strings via Secrets Manager. We follow the same split.

**Alternatives considered**:
- *Full Terraform*: Would need to rewrite ~300 lines of Copilot manifests as Terraform. No upside for a solo dev project; loses upstream alignment.
- *Full CDK*: Same issue as Terraform, plus forces a TypeScript toolchain for infra.
- *Copilot addons for everything*: Copilot addons are CloudFormation, so this is effectively "write CloudFormation". Fine for small stuff (S3 bucket access policy); impractical for RDS + Redis + CloudFront + Route 53.

**Choice**: Copilot for the 3 Fargate services. Minimal CloudFormation (one stack via `aws cloudformation deploy`) for the shared infra: RDS, ElastiCache, S3 buckets, CloudFront distributions, Route 53, ACM, SES. Call this the `amaru-core` stack.

### Decision 2: RabbitMQ as an ECS Fargate sidecar, not AWS MQ
**Rationale**: AWS MQ cheapest tier (`mq.t3.micro`, single instance) is ~$17/mo. A Fargate task running `rabbitmq:3-management` at 0.25 vCPU / 0.5 GB is ~$9/mo. Saves ~$8/mo.

**Risk**: Fargate RabbitMQ has no managed persistence by default. Accepted — mount EFS or just restart on crash (message loss is tolerable for task queues that retry).

**Alternatives**: AWS MQ ($17/mo, managed, HA upgrade path), SQS (redesign queue usage in code; big scope change).

**Choice**: Fargate RabbitMQ for launch. Document the upgrade path to AWS MQ as a 1-step swap when scale warrants it.

### Decision 3: Single NAT Gateway (not zero, not two)
**Rationale**: Fargate tasks in private subnets need outbound internet (image pulls, SES, external APIs). NAT Gateway costs ~$32/mo + data. Zero NAT = tasks in public subnets with SGs (not best practice; S3/ECR can use VPC endpoints but SES cannot easily). Two NAT = HA across AZs, doubles cost.

**Choice**: One NAT Gateway in one AZ. If that AZ goes down, backend is down (acceptable at this stage). Use VPC endpoints for S3 and ECR to reduce NAT egress costs.

### Decision 4: Frontend static hosting — S3 + CloudFront (matches upstream)
Each of landing, web, admin gets:
- Its own S3 bucket (private, OAC access from CloudFront only).
- Its own CloudFront distribution with custom domain (`app.example.com`, `admin.example.com`, `example.com`).
- SPA routing: CloudFront custom error responses map 403/404 → `/index.html` with 200.
- TLS via ACM cert (must be in us-east-1 for CloudFront).

**Alternatives**: S3 website endpoint (HTTP-only, need CloudFront anyway for HTTPS), Amplify Hosting ($0.15/GB served, simpler but ~2x cost at scale).

### Decision 5: DNS strategy for externally-registered domain
**Options**:
- **A**: Keep domain at current registrar, point NS to Route 53 hosted zone. Route 53 handles records. Most flexible. Hosted zone $0.50/mo + $0.40 per million queries.
- **B**: Keep DNS at current registrar, add CNAMEs to CloudFront/ALB, validate ACM via DNS TXT records. Works, but ACM needs manual TXT setup per cert.

**Choice**: **A** — migrate NS records to Route 53. Cleanest and cheapest long term. User action required: update nameservers at current registrar (takes 1-48 hours to propagate).

### Decision 6: CI/CD — GitHub Actions with OIDC, manual trigger for prod
**Rationale**: Upstream uses GitHub Actions + OIDC role assumption (no long-lived AWS keys). We copy that pattern but collapse dev/uat/prod into just prod. Workflow dispatch (manual trigger) by default. Auto-deploy on push to `main` as a later enhancement once confidence is built.

**Pipeline structure**:
- `.github/workflows/deploy-backend.yml`: build → ECR push → `copilot svc deploy api|worker|scheduler`.
- `.github/workflows/deploy-landing.yml`: `yarn build` → `aws s3 sync` → CloudFront invalidate.
- `.github/workflows/deploy-web.yml`: same pattern.
- `.github/workflows/deploy-admin.yml`: same pattern.

Migrations run as a separate workflow or a one-shot ECS task invoked from `deploy-backend.yml` before the ECS update.

### Decision 7: Secrets management
All secrets in AWS Secrets Manager under one secret: `amaru/prod/backend` with JSON keys matching env var names. Copilot manifests reference them as `secrets: { KEY: arn:aws:secretsmanager:...:amaru/prod/backend:KEY:: }`.

## Risks / Trade-offs

| Risk | Mitigation |
|---|---|
| RabbitMQ Fargate task crashes, loses in-flight messages | TaskIQ retries idempotent jobs; reschedule affected work manually if critical. Monitor via CloudWatch. Upgrade to AWS MQ if this becomes painful. |
| Single NAT GW AZ fails → backend down | Accepted. Restore by creating replacement NAT in another AZ (~10 min). |
| Cost creep past $150 (traffic spikes, egress) | CloudWatch billing alarm at $120 and $180. S3 Intelligent-Tiering on answer bucket. |
| Secrets Manager single secret rotation difficulty | Put truly separate concerns (DB password vs API keys) in separate secrets. Acceptable complexity. |
| Copilot version drift from upstream | Pin Copilot CLI version in GitHub Actions. Document upgrade procedure. |
| Forgotten one-time bootstrap steps (SES sandbox, ACM DNS validation) | `ARCHITECTURE.md` has a step-by-step bootstrap runbook. |

## Migration Plan

One-time bootstrap (Phase 1 of tasks.md):
1. AWS account setup: root user + billing alerts + IAM user for day-to-day.
2. Route 53 hosted zone created; NS records updated at registrar.
3. ACM cert requested in us-east-1 for `*.<domain>` (covers app/admin/api subdomains).
4. SES identity verified for `<domain>` + request production access (out of sandbox).
5. ECR repository created.
6. GitHub OIDC provider + IAM role created.

Deployment bootstrap (Phase 2):
1. Deploy `amaru-core` CloudFormation stack: VPC, subnets, NAT, RDS, ElastiCache, S3, CloudFront, Secrets Manager skeleton.
2. Populate Secrets Manager values.
3. Run `copilot init` pointing at existing manifests, then `copilot env init prod` and `copilot env deploy prod`.
4. `copilot svc deploy api`, then `worker`, then `scheduler`.
5. Run migrations via one-shot ECS task.
6. Deploy frontends: `yarn build` + `aws s3 sync` for each.
7. Smoke test all four public endpoints.

Rollback:
- **Backend**: `copilot svc rollback` or re-run deploy with previous ECR tag.
- **Frontend**: S3 versioning enabled; roll back objects or restore from previous `dist/` build tag.
- **Schema**: Alembic downgrade. Document which migrations are reversible vs breaking.

## Open Questions

1. **Domain name**: user has not shared it yet — tasks.md uses `<your-domain>` placeholder; user fills in during implementation session.
2. **Email From address**: `noreply@<domain>` assumed. SES sandbox → production access request may take 24-48h; account for that in timeline.
3. **Initial admin user**: how to bootstrap the first admin? Options: (a) run `applet seed` via ECS one-shot, (b) register via signup then manually elevate role in DB. Decide during implementation.
4. **Log retention**: CloudWatch logs default 7 days vs 30 days. 30 days adds marginal cost; recommend 30. Confirm during implementation.
