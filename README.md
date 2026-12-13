# terraform-eks-karpenter

Módulo Terraform reutilizável que prepara e instala o
[Karpenter](https://karpenter.sh/) em um cluster Amazon EKS já existente
(criado pelo módulo `terraform-eks-cluster`): IAM (node role + IRSA da
controller), fila SQS + regras EventBridge de interrupção, tags de
descoberta e o `helm_release` da controller.

## O que este módulo cria

- IAM Role + Instance Profile dedicados para os nós que o Karpenter for
  provisionar (`AmazonEKSWorkerNodePolicy`, `AmazonEKS_CNI_Policy`,
  `AmazonEC2ContainerRegistryReadOnly`, `AmazonSSMManagedInstanceCore`).
- IAM Role da controller com IRSA (trust policy federada no OIDC provider do
  cluster) e uma policy baseline para operar EC2/pricing/SSM/SQS.
- Fila SQS de interrupção + 4 regras EventBridge (Spot interruption,
  rebalance recommendation, instance state-change, AWS health event).
- Tags `karpenter.sh/discovery=<cluster_name>` nas subnets privadas e no
  security group do cluster (usadas pelo `EC2NodeClass`).
- `helm_release` da controller (`oci://public.ecr.aws/karpenter/karpenter`).

## O que este módulo **não** cria (de propósito)

O `EC2NodeClass` e o `NodePool` (CRDs do Karpenter) não são gerenciados pelo
Terraform — ficam em `manifests/*.yaml.example` para aplicar via `kubectl
apply -f` ou, preferencialmente, via Argo CD, depois que a controller já
estiver de pé. Isso evita o problema de ordenação de gerenciar CRDs com o
provider Kubernetes do Terraform antes de existirem no cluster.

## Uso

```hcl
module "karpenter" {
  source = "git::https://github.com/tech-challenge-devops/terraform-eks-karpenter-public.git?ref=v1.0.0"

  cluster_name               = module.eks.cluster_name
  cluster_endpoint           = module.eks.cluster_endpoint
  oidc_provider_arn          = module.eks.oidc_provider_arn
  oidc_provider_url          = module.eks.oidc_provider_url
  private_subnet_ids         = module.vpc.private_subnet_ids
  cluster_security_group_id  = module.eks.cluster_security_group_id

  tags = { Environment = "dev" }
}
```

Requer os providers `aws` e `helm` configurados pelo chamador (o `helm`
provider precisa apontar para o cluster de destino — ver como
`terraform-eks-infra` faz isso a partir dos outputs de `terraform-eks-cluster`).

## Depois do `terraform apply`

1. Copie `manifests/ec2nodeclass.yaml.example` e `manifests/nodepool.yaml.example`,
   substitua os placeholders pelos outputs deste módulo.
2. Aplique via `kubectl apply -f` ou publique num repositório de manifests
   consumido pelo Argo CD (ver `terraform-eks-argocd`).

O `nodepool.yaml.example` já vem configurado para usar apenas instâncias
**Graviton (arm64)** — mais baratas que as x86; as imagens dos serviços precisam
ser `linux/arm64` — e **Spot** (`karpenter.sh/capacity-type: spot`) — a opção mais econômica, viável
porque a fila de interrupção deste módulo já trata as terminações antecipadas.
Ele também inclui `expireAfter: 720h` (recicla nós a cada 30 dias, para manter
AMI/patches em dia) e `disruption.budgets` (`nodes: "20%"`, limitando quantos
nós podem ser drenados ao mesmo tempo durante consolidação). Para usar
`on-demand` em vez de (ou junto com) Spot, ajuste os `values` de
`karpenter.sh/capacity-type` no manifesto.

## Variáveis principais

| Nome | Descrição | Padrão |
|---|---|---|
| `cluster_name` | Nome do cluster EKS | — |
| `cluster_endpoint` | Endpoint da API do cluster | — |
| `oidc_provider_arn` / `oidc_provider_url` | Provedor OIDC do cluster (IRSA) | — |
| `private_subnet_ids` | Subnets elegíveis para os nós | — |
| `cluster_security_group_id` | Security Group do cluster | — |
| `karpenter_namespace` | Namespace da controller | `kube-system` |
| `karpenter_version` | Versão do chart Helm | `1.15.3` |
| `service_account_name` | ServiceAccount da controller | `karpenter` |
| `controller_replicas` | Réplicas da controller (2+ para HA, recomendado em prd) | `1` |
| `controller_resources` | Requests/limits de CPU/memória da controller | ver `variables.tf` |
| `tags` | Tags adicionais | `{}` |

## Outputs

- `controller_iam_role_arn`, `node_iam_role_arn`, `node_instance_profile_name`
- `interruption_queue_name`
- `helm_release_status`

## Segurança

A policy IAM da controller (`iam.tf`) é uma baseline funcional, não a policy
com escopo mínimo publicada pela AWS. Revise contra o
[guia oficial](https://karpenter.sh/docs/getting-started/) antes de usar em
produção.

## Exemplos e CI

`examples/dev|hml|prd` instanciam o módulo com valores fictícios (IDs de
subnet/SG, endpoint) — servem de referência de uso e alvo de validação
estática. `.github/workflows/terraform-ci.yml` roda `fmt`, `validate`
(módulo raiz + exemplos), `tflint` e `checkov` (`soft_fail: true`).

## Tags e custos

Todo recurso que aceita tag recebe, além das tags de `var.tags`:

| Tag | Valor neste módulo |
| --- | --- |
| `Module` | `terraform-eks-karpenter` (de qual repositório o recurso vem) |
| `Component` | `karpenter` (agrupa o custo por tipo de componente) |
| `Name` | `<cluster_name>-karpenter-node-role`, `-node-profile`, `-controller-role`, `-interruption` |

`Project`, `Environment`, `Application` e `CostCenter` vêm de `var.tags`:
o `terraform-eks-infra` passa as mesmas tags a todos os módulos. No Cost
Explorer, ative essas tags em *Billing → Cost allocation tags* e filtre ou
agrupe por elas (as tags demoram até 24 horas para aparecer).
