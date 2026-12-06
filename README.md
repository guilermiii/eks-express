# EKS Express

[![Status](https://img.shields.io/badge/Status-Em%20Desenvolvimento%20(WIP)-yellow?style=flat-square)](#status-do-projeto)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%201.11.0-7B42BC?style=flat-square&logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)
[![AWS Provider](https://img.shields.io/badge/AWS%20Provider-~%3E%206.0-FF9900?style=flat-square&logo=amazonwebservices&logoColor=white)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![Amazon EKS](https://img.shields.io/badge/Amazon%20EKS-v1.35-FF9900?style=flat-square&logo=amazoneks&logoColor=white)](https://aws.amazon.com/eks/)
[![Karpenter](https://img.shields.io/badge/Autoscaling-Karpenter%20v1-326CE5?style=flat-square&logo=kubernetes&logoColor=white)](https://karpenter.sh/)

> [!NOTE]
> **Projeto em desenvolvimento (WIP):** A base de infraestrutura (Backend remoto, Rede/VPC, Cluster EKS com add-ons/controllers e Auto Scaling com Karpenter) já está implementada e funcional. Os módulos de **Segurança (`04-security`)** e **Observabilidade (Prometheus/Grafana)** estão previstos na arquitetura e serão adicionados nas próximas etapas.

Repositório de Infraestrutura como Código (**IaC**) com **Terraform** para provisionamento modular de um cluster **Amazon EKS** na AWS, organizado em camadas independentes com estado remoto no **Amazon S3** e *state locking* nativo (`use_lockfile = true`).

---

## Arquitetura e Diagramas Interativos

O desenho completo da arquitetura está versionado no arquivo [`EKS.drawio`](./EKS.drawio) (contendo as abas **`General`** e **`Network`** com ícones AWS e fluxos animados).

Como o GitHub não permite `<iframe>` em arquivos Markdown, o diagrama está disponível de **duas formas interativas**:

1. **Visualizador oficial do `diagrams.net` (arquivo `.drawio` original com animações, zoom, pan e alternância entre abas):**

   [![Abrir Diagrama Interativo no diagrams.net](https://img.shields.io/badge/Diagrama%20Interativo-Abrir%20EKS.drawio%20no%20diagrams.net-F08705?style=for-the-badge&logo=diagramsdotnet&logoColor=white)](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&layers=1&nav=1&title=EKS.drawio#Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fguilermiii%2Feks-express%2Fmain%2FEKS.drawio)

   > [!TIP]
   > Também é possível abrir e editar [`EKS.drawio`](./EKS.drawio) localmente no [draw.io Desktop](https://www.drawio.com/) ou na extensão **Draw.io Integration** do VS Code.

2. **Diagramas Mermaid interativos embutidos abaixo** (com controles nativos de **zoom e pan** diretamente no GitHub, diferenciando o que já está implementado em verde sólido e o que está planejado em laranja tracejado):

### Visão Geral (`General`)

```mermaid
flowchart LR
  classDef implemented fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px,color:#1b5e20
  classDef planned fill:#fff3e0,stroke:#ef6c00,stroke-width:2px,stroke-dasharray: 5 5,color:#e65100
  classDef iac fill:#ede7f6,stroke:#5e35b1,stroke-width:2px,color:#311b92

  TF["Terraform (IaC)"]:::iac

  subgraph EDGE["Entrada e Segurança de Borda"]
    DNS["DNS - Cloudflare ativo / Route 53 ref."]:::implemented
    ELB["Elastic Load Balancer (Ingress Managed)"]:::implemented
    ACM["Amazon Certificate Manager (Exemplo / Planejado)"]:::planned
    WAF["AWS WAF - Request Filtering (04-security)"]:::planned
  end

  subgraph CLUSTER["Amazon EKS (v1.35)"]
    EKS["EKS Control Plane"]:::implemented
    NODES["EC2 Worker Nodes (Node Group + Karpenter)"]:::implemented

    subgraph WORKLOADS["Add-ons e Controllers"]
      METRICS["Metrics Server (Addon)"]:::implemented
      KARP["Karpenter (Helm Chart) - IRSA"]:::implemented
      EXTDNS["External DNS (Helm Chart)"]:::implemented
      ALB["AWS Load Balancer Controller (Helm Chart) - IRSA"]:::implemented
      CSI["AWS EBS CSI Driver (Addon) - IRSA"]:::implemented
      CNI["VPC CNI (Default Addon)"]:::implemented
      NODEEXP["Prometheus Node Exporter (Planejado)"]:::planned
    end
  end

  subgraph IAM["Identidade e Acesso"]
    OIDC["OIDC Provider (IAM / IRSA)"]:::implemented
  end

  subgraph OBS["Observabilidade"]
    CW["CloudWatch (Control Plane Logs)"]:::implemented
    AMP["Amazon Managed Prometheus (Planejado)"]:::planned
    AMG["Amazon Managed Grafana (Planejado)"]:::planned
  end

  TF -.-> DNS
  DNS -.-> ELB
  ELB -.-> ACM
  ELB -.-> WAF
  ELB -.-> EKS
  EKS -.-> NODES

  NODES -.-> METRICS
  NODES -.-> KARP
  NODES -.-> EXTDNS
  NODES -.-> ALB
  NODES -.-> CSI
  NODES -.-> CNI
  NODES -.-> NODEEXP
  NODES -.-> CW

  KARP -.->|IRSA| OIDC
  ALB -.->|IRSA| OIDC
  CSI -.->|IRSA| OIDC
  EXTDNS -.->|IRSA opcional| OIDC

  CW -.-> AMP
  AMG -.-> AMP
```

> **Legenda:**
> - **Verde (borda sólida):** já provisionado no repositório.
> - **Laranja (borda tracejada):** previsto na arquitetura alvo do `EKS.drawio` e ainda em desenvolvimento/planejamento.
> - **Nota sobre DNS:** O diagrama `EKS.drawio` ilustra Route 53 como referência; na implementação atual (`02-cluster`), o **External DNS** está configurado com **Cloudflare**, e há arquivos de referência (`.example`) para **Route 53 + ACM**.

---

### Topologia de Rede (`Network`)

```mermaid
flowchart TB
  subgraph AWS["AWS Cloud - Region (ex: us-east-1)"]
    subgraph VPC["VPC (10.0.0.0/24 - 256 IPs)"]
      IGW["Internet Gateway"]

      subgraph AZ1["Availability Zone A (ex: us-east-1a)"]
        PUB1["Public Subnet - 10.0.0.0/26 (10.0.0.0 - 10.0.0.63)"]
        NAT1["NAT Gateway 1a + EIP"]
        PRIV1["Private Subnet - 10.0.0.128/26 (10.0.0.128 - 10.0.0.191)"]
      end

      subgraph AZ2["Availability Zone B (ex: us-east-1b)"]
        PUB2["Public Subnet - 10.0.0.64/26 (10.0.0.64 - 10.0.0.127)"]
        NAT2["NAT Gateway 1b + EIP"]
        PRIV2["Private Subnet - 10.0.0.192/26 (10.0.0.192 - 10.0.0.255)"]
      end
    end

    subgraph RT["Route Tables"]
      RTPUB["Public Route Table: 10.0.0.0/24 -> local | 0.0.0.0/0 -> internet-gateway"]
      RTPRIV["Private Route Table: 10.0.0.0/24 -> local | 0.0.0.0/0 -> nat-gateway"]
    end
  end

  IGW --- PUB1
  IGW --- PUB2
  PUB1 --- NAT1
  PUB2 --- NAT2
  NAT1 -.-> PRIV1
  NAT2 -.-> PRIV2
  RTPUB -.-> PUB1
  RTPUB -.-> PUB2
  RTPRIV -.-> PRIV1
  RTPRIV -.-> PRIV2
```

| Tabela de Rotas | Destino | Alvo |
| :--- | :--- | :--- |
| **Public Route Table** | `10.0.0.0/24` | `local` |
| **Public Route Table** | `0.0.0.0/0` | `internet-gateway` |
| **Private Route Table** | `10.0.0.0/24` | `local` |
| **Private Route Table** | `0.0.0.0/0` | `nat-gateway` (por AZ) |

> **Nota sobre CIDRs:** O diagrama acima reflete a divisão `/26` presente na aba `Network` do [`EKS.drawio`](./EKS.drawio). Os blocos CIDR são totalmente parametrizáveis via variável `vpc` — no arquivo [`01-network/terraform.tfvars.example`](./01-network/terraform.tfvars.example), por exemplo, utiliza-se uma divisão em subnets `/27`.

---

## Status do Projeto

| Módulo / Camada | Diretório | Remote State (`S3 key`) | Status | Resumo |
| :--- | :--- | :--- | :--- | :--- |
| **Backend Remoto** | [`00-backend/`](./00-backend) | `prod/main.tfstate` | Concluído | Configuração base de backend S3 com criptografia, `use_lockfile = true` e `assume_role`. |
| **Rede (VPC)** | [`01-network/`](./01-network) | `prod/network.tfstate` | Concluído | VPC, 2 subnets públicas, 2 privadas (2 AZs), IGW, NAT Gateways + EIPs, Route Tables e tags EKS/Karpenter. |
| **Cluster EKS** | [`02-cluster/`](./02-cluster) | `prod/cluster.tfstate` | Concluído | EKS v1.35, Control Plane logs, Access Entry, Node Group AL2023, OIDC/IRSA, Metrics Server, EBS CSI, ALB Controller e External DNS (Cloudflare). |
| **Auto Scaling** | [`03-karpenter-auto-scaling/`](./03-karpenter-auto-scaling) | `prod/karpenter.tfstate` | Concluído | Karpenter CRDs + Controller via Helm OCI, IAM (Controller IRSA + Node Role), `EC2NodeClass` e `NodePool` (Spot/On-Demand + consolidação). |
| **Segurança** | [`04-security/`](./04-security) | — | Em andamento | Diretório criado; previsto para regras de AWS WAF, TLS/ACM e hardening. |
| **Observabilidade** | — | — | Planejado | Prometheus Node Exporter, Amazon Managed Prometheus e Amazon Managed Grafana (conforme `EKS.drawio`). |

---

## Estrutura do Repositório

```text
eks-express/
├── 00-backend/                      # Configuração base de backend S3 e provider AWS
├── 01-network/                      # VPC, Subnets, IGW, NAT Gateways, EIPs e Route Tables
│   └── terraform.tfvars.example     # Exemplo de variáveis de rede
├── 02-cluster/                      # Cluster EKS, Node Group, OIDC/IRSA, Add-ons e Helm Charts
│   ├── aws-acm.tf.example           # Exemplo de certificado ACM + validação DNS no Route 53
│   ├── data.hosted-zone.tf.example  # Exemplo de data source para Hosted Zone no Route 53
│   └── samples/                     # Manifestos Kubernetes para validação
│       ├── csi-sample-deployment.yaml
│       └── ingress-sample-deployment.yaml
├── 03-karpenter-auto-scaling/       # Karpenter (CRDs, Controller, IAM, EC2NodeClass e NodePool)
│   └── karpenter.yaml               # Deployment de exemplo para testar provisionamento de nós
├── 04-security/                     # Módulo de segurança (em desenvolvimento)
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
- Provisiona a **VPC**, **Internet Gateway**, **Elastic IPs**, **NAT Gateways** (um por subnet pública), **Route Tables** públicas e privadas e subnets distribuídas em 2 Availability Zones.
- Aplica automaticamente as tags exigidas pelo EKS e Karpenter:
  - Subnets públicas: `kubernetes.io/role/elb = "1"`
  - Subnets privadas: `kubernetes.io/role/internal-elb = "1"` e `karpenter.sh/discovery = "eks-express-cluster"`
- Exporta `vpc_id`, `internet_gateway_id`, `public_subnet_ids`, `private_subnet_ids`, `public_route_table_id` e `private_route_table_ids`.

### `02-cluster`
- **EKS Cluster (`eks-express-cluster`, v1.35):** implantado nas subnets privadas com logs do Control Plane enviados ao CloudWatch (`api`, `audit`, `authenticator`, `controllerManager`, `scheduler`).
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

---

## Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/downloads) **`> 1.11.0`**
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configurado com credenciais válidas
- [`kubectl`](https://kubernetes.io/docs/tasks/tools/) para interação e testes no cluster
- Conta AWS com:
  - Bucket S3 já criado para armazenar os estados remotos (ajuste o campo `bucket` nos arquivos `main.tf` caso utilize seu próprio bucket)
  - IAM Role configurada para `assume_role` (ARN + External ID)
- Token de API da **Cloudflare** (para o External DNS em `02-cluster`)

---

## Como Executar

> [!WARNING]
> Os arquivos `terraform.tfvars` estão listados no [`.gitignore`](./.gitignore) para evitar versionamento de segredos (ARNs, External IDs e tokens). Crie o `terraform.tfvars` localmente em cada módulo antes de rodar o Terraform. Use [`01-network/terraform.tfvars.example`](./01-network/terraform.tfvars.example) como referência para a camada de rede.

### 1. Provisionamento (em ordem)

Execute os comandos abaixo sequencialmente em cada diretório (`00-backend` -> `01-network` -> `02-cluster` -> `03-karpenter-auto-scaling`):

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

1. `03-karpenter-auto-scaling` (`terraform destroy`)
2. `02-cluster` (`terraform destroy`)
3. `01-network` (`terraform destroy`)
4. `00-backend` (`terraform destroy`)

---

## Próximos Passos

- [ ] Implementar o módulo [`04-security/`](./04-security) (AWS WAF para filtragem de requisições no ALB e provisionamento de certificados TLS com ACM).
- [ ] Adicionar stack de Observabilidade prevista no [`EKS.drawio`](./EKS.drawio) (**Prometheus Node Exporter**, **Amazon Managed Prometheus** e **Amazon Managed Grafana**).
- [ ] Adicionar arquivos `terraform.tfvars.example` para os demais módulos (`00-backend`, `02-cluster` e `03-karpenter-auto-scaling`).
