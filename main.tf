provider "aws" {
    region = "eu-central-1"
}

variable vpc_cidr_block{}
variable subnet_cider_block{}
variable availability_zone {}
variable env_prefix {}

resource "aws_vpc" "myapp_vpc" {
    cidr_block = var.vpc_cidr_block
    tags = {
        Name = "${var.env_prefix}_vpc"
    }
}

resource "aws_subnet" "myapp_subnet" {
    vpc_id = aws_vpc.myapp_vpc.id
    cidr_block = var.subnet_cider_block
    availability_zone = var.availability_zone
    tags = {
        Name = "${var.env_prefix}_subnet"
    }
}

