provider "aws" {
  
    region = "eu-central-1"
    access_key = var.access_key
    secret_key = var.secret_key
}



resource "aws_vpc" "myapp-vpc" {

    cidr_block = var.vpc_cidr_block
    tags = {
        Name= "${var.env_prefix}-vpc"

    }

}

resource "aws_subnet" "myapp-subnet-1" {

    vpc_id = aws_vpc.myapp-vpc.id
    cidr_block = var.subnet_cidr_block
    availability_zone = var.avail_zone

        tags = {

            Name= "${var.env_prefix}-subnet-1"
        }
}

resource "aws_route_table" "myapp-route-table" {
    vpc_id = aws_vpc.myapp-vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.myapp-igw.id
    }

    tags = {
        Name= "${var.env_prefix}-rtb"
    }
  
}

resource "aws_internet_gateway" "myapp-igw" {
    vpc_id = aws_vpc.myapp-vpc.id

    tags = {
        Name= "${var.env_prefix}-igw"
    }
}

resource "aws_route_table_association" "a-rtb-subnet" {

    subnet_id = aws_subnet.myapp-subnet-1.id
    route_table_id = aws_route_table.myapp-route-table.id
  
}

resource "aws_security_group" "myapp-sg" {

    name = "myapp-sg"
    vpc_id = aws_vpc.myapp-vpc.id

    ingress {

        from_port = 22
        to_port = 22
        protocol = "TCP"
        cidr_blocks = ["46.99.21.151/32"]
    }
      ingress {

        from_port = 8080
        to_port = 8080
        protocol = "TCP"
        cidr_blocks = ["0.0.0.0/0"]
      }
      egress {

        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }

     tags = {

        Name= "${var.env_prefix}-sg"
     }
  }


  data "aws_ami" "latest-amazon-linux-image" {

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


resource "aws_instance" "myapp-server" {

    ami = data.aws_ami.latest-amazon-linux-image.id
    instance_type = "t2.micro"
    

    subnet_id = aws_subnet.myapp-subnet-1.id
    vpc_security_group_ids = [aws_security_group.myapp-sg.id]
    availability_zone = var.avail_zone


    associate_public_ip_address = true
    key_name = aws_key_pair.ssh-key.id

    user_data = <<EOF
                        #!/bin/bash
                        sudo yum update -y && sudo yum install -y docker
                        sudo systemctl start docker
                        sudo usermod -aG docker ec2-user
                        docker run -p 8080:80 nginx

                  EOF

    user_data_replace_on_change = true
    tags = {

        Name= "${var.env_prefix}-ec2"
    }

  }


output "aws_ami_id" {

    value = data.aws_ami.latest-amazon-linux-image.id
}

resource "aws_key_pair" "ssh-key" {
    key_name = "terraform-keyy"
    public_key = var.my_public_key
  
}