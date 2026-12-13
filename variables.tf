variable "cluster_name" {
  description = "Nome do cluster EKS onde o Karpenter será instalado"
  type        = string
}

variable "cluster_endpoint" {
  description = "Endpoint da API do cluster EKS, usado na configuração da controller (settings.clusterEndpoint)"
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN do provedor OIDC do cluster (para a trust policy IRSA da controller)"
  type        = string
}

variable "oidc_provider_url" {
  description = "URL do provedor OIDC do cluster, sem o prefixo https:// (ex.: oidc.eks.<region>.amazonaws.com/id/XXXX)"
  type        = string
}

variable "private_subnet_ids" {
  description = "IDs das subnets privadas elegíveis para o Karpenter provisionar nós (recebem a tag karpenter.sh/discovery)"
  type        = list(string)
}

variable "cluster_security_group_id" {
  description = "Security Group gerenciado pelo EKS, usado pelos nós provisionados pelo Karpenter (recebe a tag karpenter.sh/discovery)"
  type        = string
}

variable "karpenter_namespace" {
  description = "Namespace onde a controller do Karpenter será instalada"
  type        = string
  default     = "kube-system"
}

variable "karpenter_version" {
  description = "Versão do chart Helm do Karpenter — verifique a mais recente em https://github.com/aws/karpenter-provider-aws/releases"
  type        = string
  default     = "1.15.3"
}

variable "service_account_name" {
  description = "Nome da ServiceAccount usada pela controller (deve casar com o subject da trust policy IRSA)"
  type        = string
  default     = "karpenter"
}

variable "controller_replicas" {
  description = "Quantidade de réplicas da controller do Karpenter (2+ para alta disponibilidade, recomendado em prd)"
  type        = number
  default     = 1
}

variable "controller_resources" {
  description = "Requests/limits de CPU e memória da controller do Karpenter"
  type        = any
  default = {
    requests = {
      cpu    = "200m"
      memory = "256Mi"
    }
    limits = {
      memory = "512Mi"
    }
  }
}

variable "tags" {
  description = "Tags adicionais aplicadas aos recursos IAM/SQS/EventBridge criados"
  type        = map(string)
  default     = {}
}
