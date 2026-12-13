provider "aws" {
  region = "us-east-1"
}

provider "helm" {
  kubernetes {
    host                   = "https://example-prd.eks.amazonaws.com"
    cluster_ca_certificate = base64decode("ZmFrZS1jYQ==")
    token                  = "fake-token"
  }
}

module "karpenter" {
  source = "../../"

  cluster_name              = "cloud-native-eks-prd"
  cluster_endpoint          = "https://example-prd.eks.amazonaws.com"
  oidc_provider_arn         = "arn:aws:iam::123456789012:oidc-provider/oidc.eks.us-east-1.amazonaws.com/id/EXAMPLEPRD"
  oidc_provider_url         = "oidc.eks.us-east-1.amazonaws.com/id/EXAMPLEPRD"
  private_subnet_ids        = ["subnet-00000000000000009", "subnet-00000000000000010", "subnet-00000000000000011"]
  cluster_security_group_id = "sg-000000000000000p1"

  controller_replicas = 2

  tags = {
    Environment = "prd"
  }
}
