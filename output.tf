output "vpc" {
  description = "vpc information"
  value       = aws_vpc.main
}

output "aws_availability_zones" {
  value = data.aws_availability_zones.available
}
