module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.cluster_name
  kubernetes_version = "1.37"


  endpoint_public_access = false

  enable_cluster_creator_admin_permissions = false

  authentication_mode = "API"

  upgrade_policy = {
    support_type = "STANDARD"
  }

  eks_managed_node_groups = {
    main = {
      ami_type                   = "AL2023_x86_64_STANDARD"
      instance_types             = ["t3.medium"]
      min_size                   = 2
      max_size                   = 6
      desired_size               = 2
      capacity_type              = "SPOT"
      iam_role_attach_cni_policy = false
    }
  }

  access_entries = {
    admin = {
      principal_arn = aws_iam_role.team_role["admin"].arn
      policy_associations = {
        example = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
    developer = {
      principal_arn = aws_iam_role.team_role["developer"].arn
      policy_associations = {
        example = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"
          access_scope = {
            namespaces = ["web-app"]
            type       = "namespace"
          }
        }
      }
    }

    debugger = {
      kubernetes_groups = ["debuggers"]
      principal_arn     = aws_iam_role.team_role["debugger"].arn
      policy_associations = {
        example = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }

    }
  }




  compute_config = {
    enabled = false

  }

  addons = {
    coredns = {
    }
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
  }

  vpc_id     = var.vpc_id
  subnet_ids = var.subnets_id
}



resource "aws_vpc_security_group_ingress_rule" "bastion_to_eks" {
  security_group_id            = module.eks.cluster_security_group_id
  referenced_security_group_id = var.bastion_security_group_id
  description                  = "Allow bastion access to EKS API"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}