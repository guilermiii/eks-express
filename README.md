# EKS Express

[![Status](https://img.shields.io/badge/Status-Conclu%C3%ADdo-brightgreen?style=flat-square)](#arquitetura-modular)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%201.11.0-7B42BC?style=flat-square&logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)
[![AWS Provider](https://img.shields.io/badge/AWS%20Provider-~%3E%206.0-FF9900?style=flat-square&logo=amazonwebservices&logoColor=white)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![Amazon EKS](https://img.shields.io/badge/Amazon%20EKS-v1.35-FF9900?style=flat-square&logo=amazoneks&logoColor=white)](https://aws.amazon.com/eks/)
[![Karpenter](https://img.shields.io/badge/Autoscaling-Karpenter%20v1-326CE5?style=flat-square&logo=kubernetes&logoColor=white)](https://karpenter.sh/)
[![AWS WAF](https://img.shields.io/badge/Security-AWS%20WAFv2-DD344C?style=flat-square&logo=amazonwebservices&logoColor=white)](https://aws.amazon.com/waf/)
[![Observability](https://img.shields.io/badge/Observability-AMP%20%2B%20AMG-E6522C?style=flat-square&logo=prometheus&logoColor=white)](https://aws.amazon.com/prometheus/)

Repositório **Terraform modular** de Infraestrutura como Código (**IaC**) para provisionamento completo de um cluster **Amazon EKS** na AWS — cobrindo rede multi-AZ (`for_each`), cluster EKS, controllers in-cluster, auto scaling com **Karpenter**, borda de segurança com **AWS WAFv2** e observabilidade gerenciada com **Amazon Managed Prometheus (AMP)** e **Amazon Managed Grafana (AMG)**.

Projetado com separação limpa entre **módulos reutilizáveis** ([`modules/`](./modules)) e **composições por ambiente** ([`environments/`](./environments)), utilizando estado remoto no **Amazon S3** com *state locking* nativo (`use_lockfile = true`).

---

## Arquitetura e Diagramas

O desenho completo da arquitetura está versionado no arquivo [`EKS.drawio`](./EKS.drawio) (abas **`General`** e **`Network`**):

[![Abrir Diagrama Interativo no diagrams.net](https://img.shields.io/badge/Diagrama%20Interativo-Abrir%20EKS.drawio%20no%20diagrams.net-F08705?style=for-the-badge&logo=diagramsdotnet&logoColor=white)](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&layers=1&nav=1&title=EKS.drawio#Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fguilermiii%2Feks-express%2Fmain%2FEKS.drawio)

### Visão Geral (`General`)

![Arquitetura do EKS Express](docs/img/architecture.svg)

<sub>Versão estática: [architecture.jpg](docs/img/architecture.jpg)</sub>

> **Legenda:**
> - **Verde (borda sólida):** provisionado pelos módulos em [`modules/`](./modules).
> - **Laranja (borda tracejada):** referência opcional disponível em [`examples/route53-acm/`](./examples/route53-acm).
> - **Nota sobre DNS:** O **External DNS** está configurado com **Cloudflare** em `modules/eks-addons`, mantendo IAM/exemplos prontos para **Route 53 + ACM**.

---

### Topologia de Rede (`Network`)

![Topologia de rede](docs/img/network.svg)

<sub>Versão estática: [network.jpg](docs/img/network.jpg)</sub>

| Tabela de Rotas | Subnets Associadas | Destino | Alvo |
| :--- | :--- | :--- | :--- |
| **Public Route Table** | Public Subnets (AZ `a` e `b`) | `10.0.0.0/24` | `local` |
| **Public Route Table** | Public Subnets (AZ `a` e `b`) | `0.0.0.0/0` | `internet-gateway` |
| **Private Route Table** | Private Subnets (EKS) + Private Observability Subnets (AZ `a` e `b`) | `10.0.0.0/24` | `local` |
| **Private Route Table** | Private Subnets (EKS) + Private Observability Subnets (AZ `a` e `b`) | `0.0.0.0/0` | `nat-gateway` (por AZ) |

---

## Arquitetura Modular

O repositório separa **o que provisionar** (módulos puros em `modules/`, sem `backend` nem `provider`) de **onde e como provisionar** (stacks por ambiente em `environments/<env>/`):

| Stack (`environments/prod/`) | Remote State (`S3 key`) | Providers | Módulos Compostos |
| :--- | :--- | :--- | :--- |
| [`01-foundation/`](./environments/prod/01-foundation) | `prod/foundation.tfstate` | `aws` | `modules/network`, `modules/eks`, `modules/security-waf` |
| [`02-platform/`](./environments/prod/02-platform) | `prod/platform.tfstate` | `aws`, `helm`, `kubernetes`, `kubectl` | `modules/eks-addons`, `modules/karpenter`, `modules/monitoring` |

> [!TIP]
> **Por que 2 stacks (`01-foundation` + `02-platform`)?**
> Separar a criação da infraestrutura AWS (`01-foundation`) dos recursos que dependem da API do Kubernetes (`02-platform`) segue a recomendação oficial da HashiCorp — evitando falhas de inicialização dos providers `kubernetes`/`helm`/`kubectl` no mesmo state do `aws_eks_cluster` — e reduz o deploy completo para apenas **2 execuções** do Terraform.

---

## Estrutura do Repositório

```text
eks-express/
├── modules/                                 # Módulos Terraform reutilizáveis (sem backend/provider)
│   ├── network/                             # VPC, IGW, EIPs, NAT GWs, Subnets (for_each) e Route Tables
│   ├── eks/                                 # EKS Cluster, Node Group, IAM, Access Entries, OIDC e Add-ons AWS
│   ├── eks-addons/                          # AWS Load Balancer Controller e External DNS (Cloudflare) via Helm
│   ├── karpenter/                           # Karpenter IAM, SG Tag, Helm OCI (CRDs + Controller), EC2NodeClass e NodePool
│   ├── security-waf/                        # AWS WAFv2 Web ACL (geo-blocking, AWS Managed Rules e resposta 403 JSON)
│   └── monitoring/                          # Node Exporter, Amazon Managed Prometheus, Scraper EKS e Managed Grafana
├── environments/                            # Composições concretas por ambiente (ex: prod, dev, staging)
│   └── prod/
│       ├── 01-foundation/                   # Stack 1: network + eks + security-waf
│       │   └── terraform.tfvars.example
│       └── 02-platform/                     # Stack 2: eks-addons + karpenter + monitoring
│           └── terraform.tfvars.example
├── examples/                                # Referências opcionais e manifestos Kubernetes de validação
│   ├── route53-acm/
│   │   ├── aws-acm.tf.example
│   │   └── data.hosted-zone.tf.example
│   └── kubernetes/
│       ├── csi-sample-deployment.yaml
│       ├── ingress-sample-deployment.yaml
│       └── karpenter.yaml
├── docs/img/                                # Script gerador e diagramas SVG/JPG de arquitetura e rede
├── EKS.drawio                               # Diagrama fonte da arquitetura (abas General e Network)
└── README.md
```

---

## Catálogo de Módulos

### [`modules/network`](./modules/network)
- Provisiona **VPC** (com DNS hostnames/support), **Internet Gateway**, **Elastic IPs**, **NAT Gateways** (1 por AZ), **Route Tables** públicas/privadas e subnets (`public`, `private` para EKS e `observability`) utilizando **`for_each`** indexado por AZ.
- Aplica automaticamente as tags `kubernetes.io/role/elb`, `kubernetes.io/role/internal-elb`, `karpenter.sh/discovery = var.cluster_name` e `Purpose` (`eks-express` / `Observability`).
- Exporta `vpc_id`, `internet_gateway_id`, `public_subnet_ids`, `private_subnet_ids`, `observability_subnet_ids`, `public_route_table_id` e `private_route_table_ids`.

### [`modules/eks`](./modules/eks)
- Provisiona o **Amazon EKS** (Control Plane logs no CloudWatch, `API_AND_CONFIG_MAP`, `aws_eks_access_entry` com `AmazonEKSClusterAdminPolicy`), **Managed Node Group** (AL2023), **OIDC Provider** e add-ons nativos AWS (`metrics-server` e `aws-ebs-csi-driver` com IRSA).
- Todos os nomes de IAM Roles são prefixados com `var.cluster_name` para permitir múltiplos ambientes na mesma conta AWS sem conflito.

### [`modules/security-waf`](./modules/security-waf)
- Provisiona **AWS WAFv2 Web ACL** (`REGIONAL`) com pipeline de inspeção baseada em labels:
  - `00-CountryChecker`: marca requisições fora dos países permitidos (padrão `["BR"]`) com o label `nsse:suspicious:request`.
  - 5 grupos gerenciados AWS (`AmazonIpReputationList`, `AnonymousIpList`, `SQLiRuleSet`, `BotControlRuleSet`, `CommonRuleSet`) configuráveis via `var.managed_rule_groups`.
  - `98-SuspiciousRequestFlagger` + `99-CustomForbiddenResponse`: consolida alertas e bloqueia com HTTP `403` em JSON customizado.

### [`modules/eks-addons`](./modules/eks-addons)
- Instala controllers in-cluster via Helm e Kubernetes com *feature flags* (`enable_alb_controller`, `enable_external_dns`):
  - **AWS Load Balancer Controller** (`v3.6.3`, namespace `kube-system`, IRSA).
  - **External DNS** (`v1.16.1`, namespace `external-dns`) integrado ao **Cloudflare** via Kubernetes Secret (além de IAM Role/Policy pronta para Route 53).

### [`modules/karpenter`](./modules/karpenter)
- Provisiona IAM Roles (Controller IRSA + Node Role + `aws_eks_access_entry` `EC2_LINUX`), tag `karpenter.sh/discovery` no Security Group do cluster, charts OCI (`karpenter-crd` e `karpenter` com afinidade para o Managed Node Group) e manifestos `EC2NodeClass` + `NodePool` totalmente parametrizáveis via `var.node_pool_config`.

### [`modules/monitoring`](./modules/monitoring)
- Habilita o add-on `prometheus-node-exporter`, cria o workspace **Amazon Managed Prometheus** (com logs no CloudWatch), o **AMP Managed Scraper** (`scrape-config.yaml` via `templatefile` nas subnets de observabilidade) e o workspace **Amazon Managed Grafana** (`AWS_SSO`, `SERVICE_MANAGED`, `vpc_configuration` e IAM Role com `AmazonPrometheusFullAccess`).

---

## Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/downloads) **`> 1.11.0`**
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configurado com credenciais válidas
- [`kubectl`](https://kubernetes.io/docs/tasks/tools/) para interação e testes no cluster
- Conta AWS com:
  - Bucket S3 criado para os estados remotos (ajuste o campo `bucket` em `backend.tf` e `foundation_state` se usar seu próprio bucket)
  - IAM Role configurada para `assume_role` (ARN + External ID)
  - **AWS IAM Identity Center (AWS SSO)** habilitado para acesso ao Amazon Managed Grafana
- Token de API da **Cloudflare** (para o External DNS em `02-platform`)

---

## Como Executar

> [!WARNING]
> Os arquivos `terraform.tfvars` estão no [`.gitignore`](./.gitignore) para proteger segredos (ARNs, External IDs e tokens). Copie os arquivos `terraform.tfvars.example` em cada stack e preencha seus valores antes de executar.

### 1. Provisionar `01-foundation` (Rede + EKS + WAF)

```bash
cd environments/prod/01-foundation
cp terraform.tfvars.example terraform.tfvars
# Edite terraform.tfvars com seus valores

terraform init
terraform plan
terraform apply
```

### 2. Provisionar `02-platform` (Add-ons + Karpenter + Observabilidade)

```bash
cd ../02-platform
cp terraform.tfvars.example terraform.tfvars
# Edite terraform.tfvars com seus valores

terraform init
terraform plan
terraform apply
```

### 3. Configurar acesso ao cluster (`kubectl`) e validar

```bash
aws eks update-kubeconfig --region us-east-1 --name eks-express-cluster
kubectl get nodes

# Testar armazenamento persistente (AWS EBS CSI Driver)
kubectl apply -f examples/kubernetes/csi-sample-deployment.yaml

# Testar ALB Controller + External DNS (ajuste o hostname conforme seu domínio)
kubectl apply -f examples/kubernetes/ingress-sample-deployment.yaml

# Testar provisionamento dinâmico de nós via Karpenter
kubectl apply -f examples/kubernetes/karpenter.yaml
```

### 4. Criando novos ambientes (ex.: `dev` ou `staging`)

Para criar um novo ambiente reutilizando exatamente os mesmos módulos:
1. Copie `environments/prod/` para `environments/dev/`.
2. Atualize o `key` nos arquivos `backend.tf` (ex.: `dev/foundation.tfstate` e `dev/platform.tfstate`) e `foundation_state.key`.
3. Ajuste `name_prefix`, `cluster_name`, `vpc_cidr` e tamanhos de instância nos `terraform.tfvars`.

### 5. Destruição (ordem inversa)

Remova primeiro os manifestos de teste (`kubectl delete -f examples/kubernetes/...`) e destrua as stacks na ordem inversa:

```bash
cd environments/prod/02-platform && terraform destroy
cd ../01-foundation && terraform destroy
```
