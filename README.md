# EKS Express

[![Status](https://img.shields.io/badge/Status-Conclu%C3%ADdo-brightgreen?style=flat-square)](#status-do-projeto)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%201.11.0-7B42BC?style=flat-square&logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)
[![AWS Provider](https://img.shields.io/badge/AWS%20Provider-~%3E%206.0-FF9900?style=flat-square&logo=amazonwebservices&logoColor=white)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![Amazon EKS](https://img.shields.io/badge/Amazon%20EKS-v1.35-FF9900?style=flat-square&logo=amazoneks&logoColor=white)](https://aws.amazon.com/eks/)
[![Karpenter](https://img.shields.io/badge/Autoscaling-Karpenter%20v1-326CE5?style=flat-square&logo=kubernetes&logoColor=white)](https://karpenter.sh/)
[![AWS WAF](https://img.shields.io/badge/Security-AWS%20WAFv2-DD344C?style=flat-square&logo=amazonwebservices&logoColor=white)](https://aws.amazon.com/waf/)
[![Observability](https://img.shields.io/badge/Observability-AMP%20%2B%20AMG-E6522C?style=flat-square&logo=prometheus&logoColor=white)](https://aws.amazon.com/prometheus/)

Repositório de Infraestrutura como Código (**IaC**) com **Terraform** para provisionamento modular e completo de um cluster **Amazon EKS** na AWS — cobrindo backend remoto, rede multi-AZ, cluster EKS com add-ons/controllers, auto scaling com **Karpenter**, borda de segurança com **AWS WAFv2** e stack de observabilidade gerenciada com **Amazon Managed Prometheus (AMP)** e **Amazon Managed Grafana (AMG)**.

Organizado em 6 camadas independentes com estado remoto no **Amazon S3** e *state locking* nativo (`use_lockfile = true`).

---

## Arquitetura e Diagramas

O desenho completo da arquitetura está versionado no arquivo [`EKS.drawio`](./EKS.drawio) (contendo as abas **`General`** e **`Network`** com ícones AWS e fluxos animados).

O diagrama pode ser explorado de **duas formas**:

1. **Visualizador oficial do `diagrams.net` (arquivo `.drawio` original com animações, zoom, pan e alternância entre abas):**

   [![Abrir Diagrama Interativo no diagrams.net](https://img.shields.io/badge/Diagrama%20Interativo-Abrir%20EKS.drawio%20no%20diagrams.net-F08705?style=for-the-badge&logo=diagramsdotnet&logoColor=white)](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&layers=1&nav=1&title=EKS.drawio#Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fguilermiii%2Feks-express%2Fmain%2FEKS.drawio)

   > [!TIP]
   > Também é possível abrir e editar [`EKS.drawio`](./EKS.drawio) localmente no [draw.io Desktop](https://www.drawio.com/) ou na extensão **Draw.io Integration** do VS Code.

2. **Diagramas SVG animados embutidos abaixo** (gerados por [`docs/img/generate.py`](./docs/img/generate.py)):

### Visão Geral (`General`)

![Arquitetura do EKS Express](docs/img/architecture.svg)

<sub>Versão estática: [architecture.jpg](docs/img/architecture.jpg)</sub>

> **Legenda:**
> - **Verde (borda sólida):** provisionado no repositório (`00-backend` a `05-monitoring`).
> - **Laranja (borda tracejada):** referência opcional disponível em arquivo `.example` (`02-cluster/aws-acm.tf.example` e `02-cluster/data.hosted-zone.tf.example`).
> - **Nota sobre DNS:** O diagrama `EKS.drawio` ilustra Route 53 como referência; na implementação (`02-cluster`), o **External DNS** está configurado com **Cloudflare**, mantendo exemplos prontos para **Route 53 + ACM**.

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

> **Nota sobre CIDRs:** Os blocos CIDR são totalmente parametrizáveis via variável `vpc`. O diagrama acima reflete a divisão em subnets `/27` adotada em [`01-network/terraform.tfvars.example`](./01-network/terraform.tfvars.example) (2 públicas, 2 privadas para o EKS e 2 privadas dedicadas para Observabilidade dentro da VPC `10.0.0.0/24`).

---

## Status do Projeto

| Módulo / Camada | Diretório | Remote State (`S3 key`) | Status | Resumo |
| :--- | :--- | :--- | :--- | :--- |
| **Backend Remoto** | [`00-backend/`](./00-backend) | `prod/main.tfstate` | Concluído | Configuração base de backend S3 com criptografia, `use_lockfile = true` e `assume_role`. |
| **Rede (VPC)** | [`01-network/`](./01-network) | `prod/network.tfstate` | Concluído | VPC, 2 subnets públicas, 2 privadas (EKS) e 2 privadas de observabilidade (2 AZs), IGW, NAT Gateways + EIPs, Route Tables e tags EKS/Karpenter/Purpose. |
| **Cluster EKS** | [`02-cluster/`](./02-cluster) | `prod/cluster.tfstate` | Concluído | EKS v1.35 (integrado às subnets privadas e de observabilidade), Control Plane logs, Access Entry, Node Group AL2023, OIDC/IRSA, Metrics Server, EBS CSI, ALB Controller e External DNS (Cloudflare). |
| **Auto Scaling** | [`03-karpenter-auto-scaling/`](./03-karpenter-auto-scaling) | `prod/karpenter.tfstate` | Concluído | Karpenter CRDs + Controller via Helm OCI, IAM (Controller IRSA + Node Role), `EC2NodeClass` e `NodePool` (Spot/On-Demand + consolidação). |
| **Segurança** | [`04-security/`](./04-security) | `prod/security.tfstate` | Concluído | AWS WAFv2 Web ACL (`REGIONAL`) com filtro geográfico (BR), 5 grupos gerenciados AWS, pipeline de labels (`nsse:suspicious:request`) e resposta `403` customizada em JSON. |
| **Observabilidade** | [`05-monitoring/`](./05-monitoring) | `prod/monitoring.tfstate` | Concluído | EKS Add-on `prometheus-node-exporter`, Amazon Managed Prometheus (workspace + logs CloudWatch + EKS Managed Scraper) e Amazon Managed Grafana (AWS SSO + VPC + IAM). |

---

## Estrutura do Repositório

```text
eks-express/
├── 00-backend/                      # Configuração base de backend S3 e provider AWS
├── 01-network/                      # VPC, Subnets (públicas, EKS e observabilidade), IGW, NAT Gateways, EIPs e Route Tables
│   └── terraform.tfvars.example     # Exemplo de variáveis de rede
├── 02-cluster/                      # Cluster EKS, Node Group, OIDC/IRSA, Add-ons e Helm Charts
│   ├── aws-acm.tf.example           # Exemplo de certificado ACM + validação DNS no Route 53
│   ├── data.hosted-zone.tf.example  # Exemplo de data source para Hosted Zone no Route 53
│   └── samples/                     # Manifestos Kubernetes para validação
│       ├── csi-sample-deployment.yaml
│       └── ingress-sample-deployment.yaml
├── 03-karpenter-auto-scaling/       # Karpenter (CRDs, Controller, IAM, EC2NodeClass e NodePool)
│   └── karpenter.yaml               # Deployment de exemplo para testar provisionamento de nós
├── 04-security/                     # AWS WAFv2 Web ACL (geo-blocking, AWS Managed Rules e resposta 403 customizada)
├── 05-monitoring/                   # Node Exporter, Amazon Managed Prometheus, Scraper EKS e Amazon Managed Grafana
│   └── prometheus/
│       └── scrape-config.yaml       # Configuração de scrape de pods para o AMP Managed Scraper
├── docs/img/                        # Script gerador e diagramas SVG/JPG de arquitetura e rede
├── EKS.drawio                       # Diagrama fonte da arquitetura (abas General e Network)
└── README.md
```

---

## Detalhamento dos Módulos Implementados

### `00-backend`
- Define o padrão de execução com **Terraform `> 1.11.0`** e **AWS Provider `~> 6.0`**.
- Utiliza **Amazon S3** com criptografia habilitada (`encrypt = true`) e *state locking* nativo via lockfile (`use_lockfile = true`), dispensando tabela DynamoDB.
- Autentica na AWS via `assume_role` com `role_arn` e `external_id`, aplicando `default_tags` em todos os recursos.

### `01-network`
- Provisiona a **VPC**, **Internet Gateway**, **Elastic IPs**, **NAT Gateways** (um por subnet pública), **Route Tables** públicas e privadas e 6 subnets distribuídas em 2 Availability Zones (2 públicas, 2 privadas para o EKS e 2 privadas dedicadas para Observabilidade).
- Aplica automaticamente as tags exigidas pelo EKS, Karpenter e descoberta de subnets:
  - Subnets públicas: `kubernetes.io/role/elb = "1"`
  - Subnets privadas (EKS): `kubernetes.io/role/internal-elb = "1"`, `karpenter.sh/discovery = "eks-express-cluster"` e `Purpose = "eks-express"`
  - Subnets privadas (Observabilidade): `Purpose = "Observability"` (associadas à Private Route Table para saída via NAT Gateway)
- Exporta `vpc_id`, `internet_gateway_id`, `public_subnet_ids`, `private_subnet_ids`, `public_route_table_id` e `private_route_table_ids`.

### `02-cluster`
- **EKS Cluster (`eks-express-cluster`, v1.35):** implantado nas subnets privadas (EKS + Observabilidade) com logs do Control Plane enviados ao CloudWatch (`api`, `audit`, `authenticator`, `controllerManager`, `scheduler`), exportando `name`, `arn`, `id`, `endpoint`, `certificate_authority`, `oidc_url`, `oidc_arn`, `security_group` e `nodegroup_name`.
- **Autenticação e Acesso:** `API_AND_CONFIG_MAP` com `bootstrap_cluster_creator_admin_permissions = true` e `aws_eks_access_entry` associando `AmazonEKSClusterAdminPolicy` ao `var.admin_principal_arn`.
- **Managed Node Group (`eks-express-node-group`):** 3 instâncias `t3.small` (`ON_DEMAND`, AMI `AL2023_x86_64_STANDARD`), servindo de base estável para controllers críticos (como o próprio Karpenter).
- **OIDC & IRSA:** cria o Identity Provider OIDC do cluster para concessão de permissões IAM granulares via ServiceAccount.
- **Add-ons oficiais AWS:** `metrics-server` e `aws-ebs-csi-driver` (com IRSA).
- **Controllers via Helm:**
  - `aws-load-balancer-controller` (`v3.6.3`, namespace `kube-system`, IRSA) para criação automática de ALBs a partir de recursos `Ingress`.
  - `external-dns` (`v1.16.1`) configurado com provider **Cloudflare** (token injetado via Kubernetes Secret). Exemplos de integração alternativa com Route 53 e ACM estão disponíveis em [`aws-acm.tf.example`](./02-cluster/aws-acm.tf.example) e [`data.hosted-zone.tf.example`](./02-cluster/data.hosted-zone.tf.example).

### `03-karpenter-auto-scaling`
- Consome os outputs do cluster (`endpoint`, `certificate_authority`, `oidc_arn`, `security_group`, `nodegroup_name`) diretamente via `terraform_remote_state`.
- Instala separadamente os charts OCI oficiais (`oci://public.ecr.aws/karpenter`) de **CRDs** (`karpenter-crd`) e do **Controller** (`karpenter`), com `nodeAffinity` para rodar exclusivamente no Managed Node Group e `podAntiAffinity` entre hosts.
- Provisiona a IAM Role do Controller (IRSA), a IAM Role/Instance Profile dos nós gerenciados e aplica a tag `karpenter.sh/discovery` no Security Group do cluster.
- Cria via `kubectl_manifest` (`alekc/kubectl ~> 2.1`):
  - **`EC2NodeClass` (`default`):** seleciona `al2023@latest`, subnets e security groups via tag `karpenter.sh/discovery`.
  - **`NodePool` (`default`):** arquitetura `amd64`, capacidade `spot` e `on-demand`, famílias `c`, `m`, `r`, `t` (geração `> 2`) e consolidação automática `WhenEmptyOrUnderutilized` após `1m`.

### `04-security`
- Provisiona uma **AWS WAFv2 Web ACL** (`waf-eks-express-webacl`, escopo `REGIONAL`) com ação padrão `allow` e métricas/requisições amostradas habilitadas no CloudWatch.
- Implementa uma pipeline de inspeção baseada em **labels**:
  - `00-CountryChecker` (prioridade `1`): marca requisições fora do Brasil (`BR`) com o label `nsse:suspicious:request`.
  - 5 grupos gerenciados AWS avaliados em modo `count` (prioridades `2` a `6`): `AWSManagedRulesAmazonIpReputationList`, `AWSManagedRulesAnonymousIpList`, `AWSManagedRulesSQLiRuleSet`, `AWSManagedRulesBotControlRuleSet` e `AWSManagedRulesCommonRuleSet`.
  - `98-SuspiciousRequestFlagger` (prioridade `98`): captura qualquer label do namespace `awswaf:managed:aws:` e consolida em `nsse:suspicious:request`.
  - `99-CustomForbiddenResponse` (prioridade `99`): bloqueia requisições marcadas com `nsse:suspicious:request` retornando HTTP `403` com corpo JSON customizado (`403-CustomForbiddenResponse`).

### `05-monitoring`
- Consome os outputs do cluster via `terraform_remote_state` (`prod/cluster.tfstate`) e descobre as subnets privadas de observabilidade via tag `Purpose = "Observability"`.
- **Node Exporter:** habilita o EKS Add-on oficial `prometheus-node-exporter` no cluster.
- **Amazon Managed Prometheus (AMP):** cria o workspace `eks-express-prometheus` com envio de logs para o CloudWatch Log Group `/aws/prometheus/workspaces`.
- **AMP Managed Scraper (`aws_prometheus_scraper`):** coleta métricas diretamente do cluster EKS usando as subnets de observabilidade e [`prometheus/scrape-config.yaml`](./05-monitoring/prometheus/scrape-config.yaml) (`scrape_interval: 30s`, job `pod_exporter` via `kubernetes_sd_configs`).
- **Amazon Managed Grafana (AMG):** provisiona workspace `SERVICE_MANAGED` autenticado via `AWS_SSO`, conectado à VPC (Security Group do cluster + subnets de observabilidade) e associado à IAM Role `EKSExpressGrafanaWorkspaceRole` com a policy `AmazonPrometheusFullAccess`.

---

## Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/downloads) **`> 1.11.0`**
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configurado com credenciais válidas
- [`kubectl`](https://kubernetes.io/docs/tasks/tools/) para interação e testes no cluster
- Conta AWS com:
  - Bucket S3 já criado para armazenar os estados remotos (ajuste o campo `bucket` nos arquivos `main.tf` caso utilize seu próprio bucket)
  - IAM Role configurada para `assume_role` (ARN + External ID)
  - **AWS IAM Identity Center (AWS SSO)** habilitado (necessário para acesso ao Amazon Managed Grafana em `05-monitoring`)
- Token de API da **Cloudflare** (para o External DNS em `02-cluster`)

---

## Como Executar

> [!WARNING]
> Os arquivos `terraform.tfvars` estão listados no [`.gitignore`](./.gitignore) para evitar versionamento de segredos (ARNs, External IDs e tokens). Crie o `terraform.tfvars` localmente em cada módulo antes de rodar o Terraform. Use [`01-network/terraform.tfvars.example`](./01-network/terraform.tfvars.example) como referência para a camada de rede.

### 1. Provisionamento (em ordem)

Execute os comandos abaixo sequencialmente em cada diretório (`00-backend` -> `01-network` -> `02-cluster` -> `03-karpenter-auto-scaling` -> `04-security` -> `05-monitoring`):

```bash
cd 00-backend
terraform init
terraform plan
terraform apply
```

Repita o mesmo fluxo para:
1. `01-network`
2. `02-cluster`
3. `03-karpenter-auto-scaling`
4. `04-security`
5. `05-monitoring`

### 2. Configurar acesso ao cluster (`kubectl`)

```bash
aws eks update-kubeconfig --region us-east-1 --name eks-express-cluster
kubectl get nodes
```

### 3. Validar com os manifestos de exemplo

```bash
# Testar armazenamento persistente (AWS EBS CSI Driver)
kubectl apply -f 02-cluster/samples/csi-sample-deployment.yaml

# Testar ALB Controller + External DNS (ajuste o hostname conforme seu domínio)
kubectl apply -f 02-cluster/samples/ingress-sample-deployment.yaml

# Testar provisionamento dinâmico de nós via Karpenter (ajuste réplicas se necessário)
kubectl apply -f 03-karpenter-auto-scaling/karpenter.yaml
```

### 4. Destruição (ordem inversa)

Para evitar falhas por dependências ou recursos órfãos (como ALBs, ENIs e volumes EBS), remova primeiro os manifestos de teste (`kubectl delete -f ...`) e destrua os módulos na ordem inversa:

1. `05-monitoring` (`terraform destroy`)
2. `04-security` (`terraform destroy`)
3. `03-karpenter-auto-scaling` (`terraform destroy`)
4. `02-cluster` (`terraform destroy`)
5. `01-network` (`terraform destroy`)
6. `00-backend` (`terraform destroy`)
