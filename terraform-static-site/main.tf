#############################################
# Terraform: S3 (static site) + CloudFront +
# ACM (DNS validation) + Route53 records
#
# Usage:
#   1) terraform init
#   2) terraform apply -auto-approve \
#        -var "domain_name=hassnou.com" \
#        -var "region=eu-west-1"    # or your preferred region for S3
#
# Notes:
# - ACM certificates for CloudFront MUST be in us-east-1.
# - This setup uses CloudFront Origin Access Control (OAC) to keep the S3
#   bucket private. The website is served only via CloudFront over HTTPS.
# - Route53 zone for the domain must already exist in your account.
#############################################

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.40"
    }
  }
}

#############################################
# Variables
#############################################

variable "domain_name" {
  description = "Root domain to host (e.g., example.com). Must have a public Route53 hosted zone in the account."
  type        = string
}

variable "region" {
  description = "AWS region for S3 and general resources (NOT for ACM used by CloudFront)."
  type        = string
  default     = "eu-west-1"
}

variable "create_www_record" {
  description = "Whether to also create a www.<domain> record that aliases to the apex."
  type        = bool
  default     = true
}

#############################################
# Providers
#############################################

provider "aws" {
  region = var.region
}

# us-east-1 provider is required for CloudFront certificates
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

#############################################
# Route53: find the public hosted zone for domain
#############################################

data "aws_route53_zone" "this" {
  name         = var.domain_name
  private_zone = false
}

#############################################
# ACM (us-east-1): certificate for the domain + optional www SAN
#############################################

resource "aws_acm_certificate" "cf" {
  provider          = aws.us_east_1
  domain_name       = var.domain_name
  validation_method = "DNS"

  subject_alternative_names = var.create_www_record ? [
    "www.${var.domain_name}"
  ] : []

  lifecycle {
    create_before_destroy = true
  }
}

# Create DNS validation records automatically
resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.cf.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  }
  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = data.aws_route53_zone.this.zone_id
}

resource "aws_acm_certificate_validation" "cf" {
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.cf.arn
  validation_record_fqdns = [for r in aws_route53_record.cert_validation : r.fqdn]
}

#############################################
# S3 bucket (private) to store site files
#############################################

resource "aws_s3_bucket" "site" {
  bucket = var.domain_name
}

resource "aws_s3_bucket_versioning" "site" {
  bucket = aws_s3_bucket.site.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_ownership_controls" "site" {
  bucket = aws_s3_bucket.site.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "site" {
  bucket = aws_s3_bucket.site.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Upload a simple index.html so distribution has content
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.site.id
  key          = "index.html"
  content_type = "text/html"
  content      = <<EOT
<!doctype html>
<html>
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>${var.domain_name}</title>
    <style>
      body { font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif; margin: 2rem; }
      .card { max-width: 720px; padding: 2rem; border-radius: 1rem; box-shadow: 0 10px 30px rgba(0,0,0,.06); }
      h1 { margin-top: 0; }
      code { background: #f5f5f5; padding: .2rem .4rem; border-radius: .4rem; }
    </style>
  </head>
  <body>
    <div class="card">
      <h1>It works 🎉</h1>
      <p>This static site is served from <code>S3</code> through <code>CloudFront</code> with HTTPS via <code>ACM</code>.</p>
    </div>
  </body>
</html>
EOT
}

#############################################
# CloudFront: OAC + Distribution fronting the S3 bucket
#############################################

# Origin Access Control (recommended over legacy OAI)
resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "${var.domain_name}-oac"
  description                       = "OAC for ${var.domain_name}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

locals {
  aliases = var.create_www_record ? [var.domain_name, "www.${var.domain_name}"] : [var.domain_name]
}

resource "aws_cloudfront_distribution" "site" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "${var.domain_name} static site"
  default_root_object = "index.html"

  aliases = local.aliases

  origin {
    domain_name              = aws_s3_bucket.site.bucket_regional_domain_name
    origin_id                = "s3-origin-${aws_s3_bucket.site.id}"
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "s3-origin-${aws_s3_bucket.site.id}"

    viewer_protocol_policy = "redirect-to-https"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  price_class = "PriceClass_100" # change if you need wider edge coverage

  viewer_certificate {
    acm_certificate_arn            = aws_acm_certificate_validation.cf.certificate_arn
    ssl_support_method             = "sni-only"
    minimum_protocol_version       = "TLSv1.2_2021"
  }

  depends_on = [aws_acm_certificate_validation.cf]
}

# Allow CloudFront (this distribution) to read from the bucket via OAC
# NOTE: This policy explicitly restricts access to the single distribution ARN
resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.site.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowCloudFrontServicePrincipalReadOnly"
        Effect   = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.site.arn,
          "${aws_s3_bucket.site.arn}/*"
        ]
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.site.arn
          }
        }
      }
    ]
  })
}

#############################################
# Route53: ALIAS records to CloudFront
#############################################

# Apex A/AAAA -> CloudFront
resource "aws_route53_record" "apex_a" {
  zone_id = data.aws_route53_zone.this.zone_id
  name    = var.domain_name
  type    = "A"
  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "apex_aaaa" {
  zone_id = data.aws_route53_zone.this.zone_id
  name    = var.domain_name
  type    = "AAAA"
  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}

# Optional www -> CloudFront as well
resource "aws_route53_record" "www_a" {
  count   = var.create_www_record ? 1 : 0
  zone_id = data.aws_route53_zone.this.zone_id
  name    = "www.${var.domain_name}"
  type    = "A"
  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "www_aaaa" {
  count   = var.create_www_record ? 1 : 0
  zone_id = data.aws_route53_zone.this.zone_id
  name    = "www.${var.domain_name}"
  type    = "AAAA"
  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}

#############################################
# Outputs
#############################################

output "bucket_name" {
  value       = aws_s3_bucket.site.bucket
  description = "S3 bucket name hosting the site content."
}

output "cloudfront_domain" {
  value       = aws_cloudfront_distribution.site.domain_name
  description = "CloudFront domain; use while DNS/SSL propagate."
}

output "site_url" {
  value       = "https://${var.domain_name}"
  description = "Your final website URL."
}
