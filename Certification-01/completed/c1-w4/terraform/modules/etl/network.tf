data "aws_subnet" "public_a" {
  id = var.public_subnet_a_id
}

data "aws_security_group" "db_sg" {
  id = var.db_sg_id
}

output "data_lake_bucket_id" {
  value = var.data_lake_bucket
}

output "scripts_bucket_id" {
  value = var.scripts_bucket
}
