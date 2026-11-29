output "vpc_id" {
  type  = string
  value = module.vpc.vpc_id
}

output "private_subnets_id" {
  type  = list(string)
  value = module.vpc.private_subnets
}