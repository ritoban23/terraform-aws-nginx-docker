provider "aws" {
    region = "eu-central-1"
}

variable vpc_cidr_block{}
variable subnet_cider_block{}
variable availability_zone {}
variable env_prefix {}
variable my_ip {}
variable instance_type {}
variable public_key_path {}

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

resource "aws_default_security_group" "default_sg" {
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
        Name = "${var.env_prefix}_default_sg"
    }
}

data "aws_ami" "latest_amazon_linux_image" {
    most_recent = true
    owners = ["amazon"]
    filter {
        name = "name"
        values = ["amzn2-ami-kernel-*-x86_64-gp2"]
    }
    filter {
        name = "virtualization-type"
        values = ["hvm"]
    }
}

output "ami_id" {
    value = data.aws_ami.latest_amazon_linux_image.id
}

output "ec2_public_ip" {
    value = aws_instance.myapp_instance.public_ip
}

resource "aws_key_pair" "server_key" {
    key_name = "server_key"
    public_key = file(var.public_key_path)
}

resource "aws_instance" "myapp_instance" {
    ami = data.aws_ami.latest_amazon_linux_image.id
    instance_type = var.instance_type

    subnet_id = aws_subnet.myapp_subnet.id
    vpc_security_group_ids = [aws_default_security_group.default_sg.id]
    availability_zone = var.availability_zone

    associate_public_ip_address = true
    key_name = aws_key_pair.server_key.key_name

    # user_data = file("entry_script.sh")

    user_data_replace_on_change = true

    connection {
        type = "ssh"
        host = self.public_ip
        user = "ec2-user"
        private_key = file(var.private_key_location)

    }
    
    //provisers do not work very well and are a last resort as per terraform docs
    provisioner "file" {
        source = "entry_script.sh"
        destination = "/home/ec2-user/entry_script_on_ec2.sh"
    }

    provisioner "remote-exec" {
        script = "entry_script_on_ec2.sh"
    }

    provisioner "local-exec" {
        command = "echo 'Instance created' ${self.public_ip}"
    }

    tags = {
        Name = "${var.env_prefix}_instance"
    }
}