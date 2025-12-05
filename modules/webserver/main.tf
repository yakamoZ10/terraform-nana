resource "aws_security_group" "myapp-sg" {

    name = "myapp-sg"
    vpc_id = var.vpc_id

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
    

    subnet_id = var.subnet_id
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