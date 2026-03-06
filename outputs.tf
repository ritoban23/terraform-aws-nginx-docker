output "ec2_public_ip" {
  value = module.webserver.ec2_public_ip
}

output "ami_id" {
  value = module.webserver.ami_id
}
