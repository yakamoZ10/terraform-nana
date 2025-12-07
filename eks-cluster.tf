module "eks"  {

    source = "terraform-aws-modules/eks/aws"
    version = "19.17.2"

    cluster_name = "myapp-eks-cluster"
    cluster_version = "1.28"
    subnet_ids = module.vpc.private_subnets
    vpc_id = module.vpc.vpc_id

    tags = {

            enviroment = "development"
            application = "myapp"
    }

    eks_managed_node_groups = {

        
        dev = {

            min_size = 1
            max_size = 3
            desired_size = 2      

            instance_types = ["t2.small"]      
        }                

    }

}