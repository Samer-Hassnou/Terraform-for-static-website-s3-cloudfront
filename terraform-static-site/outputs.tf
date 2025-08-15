output "bucket_name" {
  value       = aws_s3_bucket.site.bucket
  description = "S3 bucket name hosting the site content."
}

output "cloudfront_domain" {
  value       = aws_cloudfront_distribution.site.domain_name
  description = "CloudFront domain; use while DNS/SSL propagate."
}

output "site_url" {
  value       = "https://"
  description = "Your final website URL."
}
