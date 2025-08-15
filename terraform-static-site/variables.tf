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
