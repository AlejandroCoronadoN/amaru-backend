## ADDED Requirements

### Requirement: Each frontend app is hosted as S3 + CloudFront
The landing, web, and admin apps SHALL each be deployed as a private S3 bucket accessed only through a CloudFront distribution with Origin Access Control (OAC).

#### Scenario: Private buckets
- **WHEN** an operator checks the S3 bucket policies for `amaru-prod-landing`, `amaru-prod-web`, `amaru-prod-admin`
- **THEN** each bucket blocks all public access and grants read only to its CloudFront OAC principal

#### Scenario: CloudFront serves content
- **WHEN** a browser requests `https://<domain>/index.html`
- **THEN** CloudFront returns the landing page with HTTP 200 and `x-cache: Hit from cloudfront` or `Miss from cloudfront`

### Requirement: Frontend apps reach the backend at the public API URL
Each frontend app build SHALL embed `VITE_API_HOST=https://api.<domain>/` (or `REACT_APP_API_DOMAIN=https://api.<domain>` for admin) in its production build.

#### Scenario: Web app login targets prod API
- **WHEN** a user logs in on `https://app.<domain>`
- **THEN** the XHR request goes to `https://api.<domain>/auth/login` and receives a valid JWT

### Requirement: SPA routing works via CloudFront error responses
Each CloudFront distribution SHALL map 403 and 404 responses from S3 to `/index.html` with HTTP 200 so client-side routing works.

#### Scenario: Deep link loads
- **WHEN** a user navigates directly to `https://admin.<domain>/applets/<id>/builder`
- **THEN** CloudFront returns `/index.html` and the React Router renders the builder view

### Requirement: Custom domain + ACM TLS for each distribution
Each CloudFront distribution SHALL use an ACM certificate (in us-east-1) and its assigned custom domain: `<domain>` (landing), `app.<domain>` (web), `admin.<domain>` (admin).

#### Scenario: TLS certificate is valid
- **WHEN** a browser loads any of the three URLs
- **THEN** the TLS certificate presented is issued by Amazon Trust Services and covers the requested hostname

### Requirement: Route 53 hosted zone resolves all four public hostnames
A single Route 53 hosted zone for `<domain>` SHALL contain A/AAAA ALIAS records mapping `<domain>`, `app.<domain>`, `admin.<domain>` to the three CloudFront distributions, and `api.<domain>` to the backend ALB.

#### Scenario: DNS resolution
- **WHEN** `dig app.<domain>` is run
- **THEN** the response contains an A record that resolves to a CloudFront edge IP
