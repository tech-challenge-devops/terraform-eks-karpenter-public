provider "aws" {
  region = "us-east-1"
}

provider "helm" {
  kubernetes {
    host                   = "https://example-dev.eks.amazonaws.com"
    cluster_ca_certificate = base64decode("ZmFrZS1jYQ==")
    token                  = "fake-token"
  }
}

module "karpenter" {
  source = "../../"

  cluster_name              = "cloud-native-eks-dev"
  cluster_endpoint          = "https://example-dev.eks.amazonaws.com"
  oidc_provider_arn         = "arn:aws:iam::123456789012:oidc-provider/oidc.eks.us-east-1.amazonaws.com/id/EXAMPLEDEV"
  oidc_provider_url         = "oidc.eks.us-east-1.amazonaws.com/id/EXAMPLEDEV"
  private_subnet_ids        = ["subnet-00000000000000001", "subnet-00000000000000002"]
  cluster_security_group_id = "sg-000000000000000d1"

  tags = {
    Environment = "dev"
  }
}
