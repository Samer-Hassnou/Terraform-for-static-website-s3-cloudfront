 
# Terraform: Static Website on AWS (S3 + CloudFront + ACM + Route53)

##  Overview
This Terraform project automates the deployment of a secure **static website** on AWS using:

- **Amazon S3** – Private bucket for hosting static files.
- **Amazon CloudFront** – CDN to serve content globally over HTTPS.
- **AWS ACM** – SSL/TLS certificate with DNS validation.
- **Amazon Route53** – DNS records to point your domain to CloudFront.

The website files are stored in a **private S3 bucket**, and only CloudFront is allowed to access them via **Origin Access Control (OAC)**. Visitors always connect over HTTPS.

---

## 🛠 Requirements
Before using this Terraform configuration, you need:

1. **Terraform** v1.6.0 or newer.
2. **AWS CLI** configured with credentials that have permissions for:
   - S3
   - CloudFront
   - ACM
   - Route53
3. A **public hosted zone** in Route53 for your domain (already created).
4. Your domain name registered and pointing to Route53.

---

##  Usage

### 1. Clone the repository
```bash
git clone https://github.com/your-username/terraform-s3-cloudfront.git
cd terraform-s3-cloudfront
````

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Apply the configuration

Replace `example.com` and region if needed:

```bash
terraform apply -auto-approve \
  -var "domain_name=example.com" \
  -var "region=eu-west-1"
```

---

##  What this configuration creates

1. **ACM Certificate** in `us-east-1` with DNS validation via Route53.
2. **Private S3 Bucket** with:

   * Versioning enabled
   * Public access blocked
3. **CloudFront Distribution** with:

   * OAC (Origin Access Control) to S3
   * HTTPS redirection
4. **Route53 Records**:

   * Apex (`example.com`) A & AAAA alias to CloudFront
   * Optional `www.example.com` record
5. **Sample `index.html`** so you can test immediately.

---

##  Outputs

After applying, Terraform will output:

* `bucket_name` – The S3 bucket name
* `cloudfront_domain` – Temporary CloudFront domain (use before DNS/SSL propagation)
* `site_url` – Final website URL

---

##  Notes

* **ACM for CloudFront must be in `us-east-1`** (this is an AWS requirement).
* DNS propagation may take several minutes.
* If you disable `create_www_record`, only the root domain will be set up.

---

##  Cleanup

To delete all resources:

```bash
terraform destroy -auto-approve
```

---

##  License

MIT License – feel free to use and modify.

```
 