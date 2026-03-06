provider "aws" {
  region = "eu-central-1"
}

resource "aws_vpc" "myapp_vpc" {
  cidr_block = var.vpc_cidr_block
  tags = {
    Name = "${var.env_prefix}_vpc"
  }
}

module "subnet" {
  source                 = "./modules/subnet"
  subnet_cidr_block      = var.subnet_cider_block
  availability_zone      = var.availability_zone
  env_prefix             = var.env_prefix
  vpc_id                 = aws_vpc.myapp_vpc.id
  default_route_table_id = aws_vpc.myapp_vpc.default_route_table_id
}

module "webserver" {
  source               = "./modules/webserver"
  vpc_id               = aws_vpc.myapp_vpc.id
  my_ip                = var.my_ip
  env_prefix           = var.env_prefix
  public_key_path      = var.public_key_path
  private_key_location = var.private_key_location
  instance_type        = var.instance_type
  subnet_id            = module.subnet.subnet_id
  availability_zone    = var.availability_zone
}