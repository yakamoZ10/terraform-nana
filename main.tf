

resource "aws_vpc" "myapp-vpc" {

    cidr_block = var.vpc_cidr_block
    tags = {
        Name= "${var.env_prefix}-vpc"

    }

}

module "myapp-subnet" {

    source = "./modules/subnet"
    subnet_cidr_block = var.subnet_cidr_block
    avail_zone = var.avail_zone
    env_prefix = var.env_prefix
    vpc_id = aws_vpc.myapp-vpc.id
    vpc_cidr_block = var.vpc_cidr_block
    
}


module "myapp-server" {

  source = "./modules/webserver"
  vpc_id = aws_vpc.myapp-vpc.id
  env_prefix = var.avail_zone
  subnet_id = module.myapp-subnet.subnet.id
  avail_zone = var.avail_zone
  my_public_key = var.my_public_key

}