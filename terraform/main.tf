# Get the identity of the currently authenticated AWS user or role
data "aws_caller_identity" "current" {}

# Display AWS account details
output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "aws_arn" {
  value = data.aws_caller_identity.current.arn
}