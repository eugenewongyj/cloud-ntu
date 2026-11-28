variable "admin_cidr" {
  description = "Public IPv4 CIDR allowed to access the EKS API"
  type        = string
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.16.0"

  name               = "argocd-assignment"
  kubernetes_version = "1.35"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnets

  # Kubernetes API access
  endpoint_public_access       = true
  endpoint_private_access      = true
  endpoint_public_access_cidrs = [var.admin_cidr]

  # Grant the Terraform caller administrator access
  enable_cluster_creator_admin_permissions = true

  # Avoid extended support charges
  upgrade_policy = {
    support_type = "STANDARD"
  }

  # Disable EKS Auto Mode
  compute_config = {
    enabled = false
  }

  # Minimise additional costs for this lab
  enabled_log_types           = []
  create_cloudwatch_log_group = false

  create_kms_key    = false
  encryption_config = null

  # Essential Kubernetes add-ons
  addons = {
    coredns    = {}
    kube-proxy = {}

    vpc-cni = {
      before_compute = true
    }
  }

  # EKS Managed Node Group
  eks_managed_node_groups = {
    assignment = {
      name = "assignment-nodegroup"

      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"

      min_size     = 1
      max_size     = 1
      desired_size = 1

      use_custom_launch_template = false
      disk_size                  = 20

      iam_role_attach_cni_policy = true
    }
  }
}