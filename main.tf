provider "aws" {
    region = "eu-central-1"
}

variable vpc_cidr_block{}
variable subnet_cider_block{}
variable availability_zone {}
variable env_prefix {}
variable my_ip {}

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

# resource "aws_route_table" "myapp_route_table" {
#     vpc_id = aws_vpc.myapp_vpc.id

#     route {
#         cidr_block = "0.0.0.0/0"
#         gateway_id = aws_internet_gateway.myapp_igw.id
#     }

#     tags = {
#         Name = "${var.env_prefix}_resource_table"
#     }
# }
    
resource "aws_internet_gateway" "myapp_igw" {
    vpc_id = aws_vpc.myapp_vpc.id
    tags = {
        Name = "${var.env_prefix}_igw"
    }
}   

# resource "aws_route_table_association" "a_rtb_subnet" {
#     subnet_id = aws_subnet.myapp_subnet.id
#     route_table_id = aws_route_table.myapp_route_table.id
# }

##route table association not needed as we are using default route table

resource "aws_default_route_table" "default_route_table" {
    default_route_table_id = aws_vpc.myapp_vpc.default_route_table_id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.myapp_igw.id
    }

    tags = {
        Name = "${var.env_prefix}_default_route_table"
    }
}

resource "aws_security_group" "myapp_sg" {
    name = "${var.env_prefix}_sg"
    description = "Security group for myapp"
    vpc_id = aws_vpc.myapp_vpc.id

    ingress {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = [var.my_ip]
    }

    ingress {
        from_port = 8080
        to_port = 8080
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        prefix_list_ids = []
    }

    tags = {
        Name = "${var.env_prefix}_sg"
    }
}
