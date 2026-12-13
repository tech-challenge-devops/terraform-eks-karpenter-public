provider "aws" {
  region = "us-east-1"
}

provider "helm" {
  kubernetes {
    host                   = "https://example-hml.eks.amazonaws.com"
    cluster_ca_certificate = base64decode("ZmFrZS1jYQ==")
    token                  = "fake-token"
  }
}

module "karpenter" {
  source = "../../"

  cluster_name              = "cloud-native-eks-hml"
  cluster_endpoint          = "https://example-hml.eks.amazonaws.com"
  oidc_provider_arn         = "arn:aws:iam::123456789012:oidc-provider/oidc.eks.us-east-1.amazonaws.com/id/EXAMPLEHML"
  oidc_provider_url         = "oidc.eks.us-east-1.amazonaws.com/id/EXAMPLEHML"
  private_subnet_ids        = ["subnet-00000000000000005", "subnet-00000000000000006"]
  cluster_security_group_id = "sg-000000000000000h1"

  tags = {
    Environment = "hml"
  }
}
