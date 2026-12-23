output "role_name" {
  description = "Name of the IAM role created by the code under test"
  value       = module.under_test.role_name
}

output "role_arn" {
  description = "ARN of the IAM role created by the code under test"
  value       = module.under_test.role_arn
}
