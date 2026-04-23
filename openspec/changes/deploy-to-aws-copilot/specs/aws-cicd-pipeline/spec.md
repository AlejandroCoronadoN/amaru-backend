## ADDED Requirements

### Requirement: GitHub Actions authenticate to AWS via OIDC
All deployment workflows SHALL assume an IAM role via GitHub's OIDC provider — no long-lived AWS access keys in GitHub secrets.

#### Scenario: Role assumption succeeds
- **WHEN** a workflow starts and calls `aws-actions/configure-aws-credentials` with the GitHub OIDC role ARN
- **THEN** subsequent `aws` CLI calls in the workflow succeed without additional credential configuration

### Requirement: Backend deploy workflow builds, migrates, and deploys
The backend deploy workflow SHALL build the Docker image, push it to ECR, run migrations as a one-shot ECS task, then update the `api`, `worker`, and `scheduler` services via `copilot svc deploy`.

#### Scenario: Successful backend deploy
- **WHEN** the operator triggers `deploy-backend.yml` on `workflow_dispatch`
- **THEN** the workflow completes all steps in order and all three ECS services reach `PRIMARY` deployment state with the new image

#### Scenario: Build failure halts deploy
- **WHEN** the Docker build step fails
- **THEN** no ECR push, no migration run, no `copilot svc deploy` invocation, and the workflow exits non-zero

### Requirement: Each frontend has its own deploy workflow
Landing, web, and admin SHALL each have a GitHub Actions workflow that runs `yarn build`, syncs `dist/` to the corresponding S3 bucket, and invalidates the matching CloudFront distribution path `/*`.

#### Scenario: Frontend deploy updates CDN
- **WHEN** the operator triggers `deploy-web.yml`
- **THEN** the new build is in `amaru-prod-web`, the CloudFront invalidation completes, and the next request to `app.<domain>` serves the new bundle

### Requirement: Workflows are triggered manually for prod
All four deploy workflows SHALL default to `workflow_dispatch` (manual trigger) — not automatic on push to main.

#### Scenario: No accidental prod deploy
- **WHEN** a developer pushes a commit to `main`
- **THEN** no deploy workflow runs automatically
