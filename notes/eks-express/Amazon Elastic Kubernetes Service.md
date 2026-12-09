# Amazon Elastic Kubernetes Service

- Serviço de Kubernetes gerenciado pela AWS (PaaS) — o Control Plane fica sob responsabilidade da AWS.
- **Quando utilizar?** Quando há necessidade de fazer um controle minucioso da infraestrutura e das aplicações.
- **ECS (Elastic Container Service):** orquestrador de containers proprietário da AWS — não é Kubernetes.

---

## Amazon VPC CNI — Container Network Interface

No Kubernetes, todo `Pod` precisa de um endereço IP para conversar com outros Pods e com serviços externos. Quem faz esse trabalho de entregar IPs e conectar os Pods à rede é um plugin chamado **CNI** (_Container Network Interface_).

O **Amazon VPC CNI** é o plugin padrão do **EKS**. O diferencial dele é não criar _overlay_ sobre a rede, já que cada Pod ganha um IP direto da VPC. Um caso de uso clássico é um Pod enviando conexão diretamente para um RDS ou para outra instância EC2 na mesma rede.

Uma instância `EC2` possui uma interface de rede atribuída a ela chamada **ENI** (_Elastic Network Interface_), que atua como interface primária (`eth0`), podendo receber também ENIs secundárias. O `VPC CNI` aloca IPs secundários nessa interface e, quando um Pod precisa subir, ele recebe um desses IPs secundários da ENI.

![Amazon VPC CNI e ENI](assets/00-vpc-cni-eni.svg)

---

## Add-ons

São componentes extras que rodam dentro do próprio cluster Kubernetes — geralmente como Pods no namespace `kube-system` — e entregam funções essenciais de rede, DNS, armazenamento e monitoramento. O próprio **Amazon VPC CNI** é um _add-on_.

Os **AWS Add-ons** são recursos pré-prontos e mantidos pela AWS ou por parceiros e comunidades via Marketplace, documentação oficial e GitHub.

### Metrics Server (Add-on)

Componente que habilita no `kubectl` a visualização do uso de CPU e memória dos objetos do cluster (Pods, Nodes etc.) e viabiliza duas funções centrais:

- **HPA** (`Horizontal Pod Autoscaler`): escala a quantidade de réplicas de `Pods` em `Deployments` e `StatefulSets`.
- **VPA** (`Vertical Pod Autoscaler`): ajusta CPU e memória dos `Pods`.

Para acionar uma política de escala, precisamos do servidor de métricas. As métricas em si já ficam disponíveis no `kubelet`, e esse _add-on_ atua como uma extensão do `API Server`. Nos guias da AWS há uma seção de _community add-ons_ onde se encontra o **Metrics Server**.

Feito o deploy do `metrics-server`, passamos a ter disponível o comando `kubectl top <objeto>`.

### EBS Container Storage Interface (CSI)

`EBS` (_Elastic Block Storage_) são volumes — discos virtuais na AWS. O disco físico no servidor ganha um endereço de rede e, quando provisionamos um volume, é anexado um bloco com o espaço solicitado.

O **EBS CSI** também é um _add-on_, e o trabalho dele é provisionar volumes `EBS` de forma estática ou dinâmica:

- **Estático (`Static`):** consome um volume `EBS` já existente.
- **Dinâmico:** cria o volume automaticamente e o anexa ao Pod que solicitou aquele recurso.

**Cenário de exemplo:** em um _autoscaling_ de nodes/pods, o provisionamento estático não consegue criar novos volumes EBS, fazendo os Pods ficarem pendentes até que os discos sejam criados manualmente. Já o provisionamento dinâmico cria e anexa tudo de forma automática.

![Provisionamento Dinâmico vs. Estático](assets/01-ebs-dynamic-vs-static.svg)

Uma opção interessante é `Binding Mode = WaitForFirstConsumer`, que aguarda até que algum Pod realmente precise de um `EBS` em vez de já deixar o volume provisionado sem uso — não faz sentido gastar dinheiro à toa.

![Fluxo PVC, StorageClass e PV](assets/02-pvc-pv-storageclass.svg)

O provisionamento automático envolve o `PVC` (_Persistent Volume Claim_). Para tudo isso funcionar, precisamos do _add-on_ **EBS CSI** configurado com **OIDC** e **IRSA**.

---

## OpenID Connect Provider (OIDC) e IAM Role for Service Account (IRSA)

**OIDC** é um protocolo de autenticação e autorização que habilita a conectividade segura entre um cliente principal (recursos da AWS) e um cliente externo (neste caso, o cluster Kubernetes).

Dentro do Kubernetes existe o recurso **Service Account**. Fazendo um comparativo, é como se fosse uma role ou um usuário no IAM: o **Service Account é a identidade do Pod**.

![OIDC Provider e IRSA](assets/03-oidc-irsa.svg)

### Implementando OIDC e IRSA para o CSI funcionar

O objetivo aqui é mapear o Service Account do Pod do `CSI` com uma Role na AWS que tenha permissão para operar e provisionar volumes `EBS`.

Como o Pod de CSI precisa ser implantado junto de sua Service Account, criamos a Role, a Service Account e o mapeamento entre elas. Há várias maneiras de fazer essa configuração; a minha foi baseada no guia oficial da AWS, convertida para Terraform:

https://docs.aws.amazon.com/eks/latest/userguide/ebs-csi.html

```hcl
# https://docs.aws.amazon.com/eks/latest/userguide/ebs-csi.html
# Console: IAM > Identity Providers > Add provider > OpenID Connect
resource "aws_iam_openid_connect_provider" "kubernetes" {
  # Provider URL (Cluster EKS OIDC) disponível no console
  url = aws_eks_cluster.this.identity[0].oidc[0].issuer
  client_id_list = [
    "sts.amazonaws.com",
  ]
}

# Habilitando EBS CSI — Criação da Role (IRSA)
resource "aws_iam_role" "container_storage_interface" {
  name = "AmazonEKS_EBS_CSI_DriverRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRoleWithWebIdentity"
      Effect = "Allow"
      Principal = {
        Federated = aws_iam_openid_connect_provider.kubernetes.arn
      }
      Condition = {
        StringEquals = {
          "${local.eks_oidc_url}:aud" = "sts.amazonaws.com"
          "${local.eks_oidc_url}:sub" = "system:serviceaccount:kube-system:ebs-csi-controller-sa"
        }
      }
    }]
  })
}
```

---

### Load Balancer Controller

Recurso que roda dentro do cluster Kubernetes monitorando a criação de objetos `Ingress` e provisionando balanceadores de carga automaticamente, como ilustrado abaixo:

![Fluxo do AWS Load Balancer Controller](assets/04-alb-controller-flow.svg)

**Helm** é o gerenciador de pacotes do Kubernetes. O **Load Balancer Controller** é implantado via Helm e, uma vez no ar, monitora os `Ingress`: quando encontra um, acessa a API da AWS e cria um **ALB** (_Application Load Balancer_). Em outras nuvens o balanceador muda, mas a ideia é a mesma.

![Roteamento de tráfego via Ingress](assets/05-ingress-routing.svg)

O que precisamos fazer?
- Adicionar o provider do `helm`.
- Consultar a documentação oficial e converter os passos de CLI/JSON para código Terraform.
- Criar a IAM Role com as policies necessárias.

> **Obs.:** o código abaixo não inclui a seção de IAM porque a policy oficial em JSON é bem extensa — copie direto do repositório ou peça para uma LLM converter a partir do _user guide_ da AWS.

```hcl
# Especificação do AWS Load Balancer Controller via Helm
resource "helm_release" "load_balancer_controller" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = "3.6.3"
  namespace  = "kube-system"

  # OBS: os valores "vpcId", "region" e "serviceAccount" são necessários; no registry são listados
  # como opcionais, mas comigo não subiu sem esses parâmetros.
  # Até sobe sem o serviceAccount, mas na hora de fazer deploy de um Ingress o ALB não é criado.
  # Troubleshooting identificado nos logs e no describe do EKS.
  set = [
    {
      name  = "serviceAccount.name"
      value = "aws-load-balancer-controller"
    },
    {
      name  = "serviceAccount.create"
      value = true
    },
    {
      name  = "clusterName"
      value = aws_eks_cluster.this.id
    },
    {
      name  = "vpcId"
      value = data.aws_vpc.this.id
    },
    {
      name  = "region"
      value = var.region
    },
    {
      # Passando o ARN da Role para que, ao criar o Ingress, o ALB seja provisionado
      name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
      value = aws_iam_role.load_balancer_controller.arn
    }
  ]

  # Evita race condition ao rodar terraform apply do zero, garantindo que policies e acesso existam antes
  depends_on = [
    aws_iam_role_policy_attachment.load_balancer_controller,
    aws_eks_access_policy_association.admin_user,
  ]
}
```

---

## External DNS

Com o Route 53 configurado e o Load Balancer Controller funcionando (ao implantar um `Ingress`, um ALB sobe), podemos instalar o **External DNS**, também via Helm, seguindo o mesmo padrão de Role + Service Account. Depois, basta adicionar a anotação do domínio no manifesto do `Ingress` para que o External DNS crie o apontamento no Route 53 para o ALB e valide o certificado.

Ele também pode ser integrado a vários outros provedores de DNS, como o **Cloudflare**. Como o curso aborda uma solução _full AWS_, a integração padrão é com o Route 53. Deixei também o exemplo com Cloudflare, já que minha conta era _free tier_ e eu não queria gerar custo extra — mas vale entender como funciona o Route 53 para avaliar se faz sentido no seu cenário.

A configuração também foi convertida dos _user guides_ da AWS para Terraform:

```hcl
# Especificação do External DNS via Helm (exemplo com Route 53)
resource "helm_release" "external_dns" {
  name             = "external-dns"
  repository       = "https://kubernetes-sigs.github.io/external-dns/"
  chart            = "external-dns"
  version          = "1.16.1"
  namespace        = "external-dns"
  create_namespace = true

  set = [
    {
      # Passando o ARN da Role para o External DNS gerenciar registros no Route 53
      name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
      value = aws_iam_role.external_dns.arn
    }
  ]

  # Evita race condition ao rodar terraform apply do zero
  depends_on = [
    aws_iam_role_policy_attachment.external_dns,
    aws_eks_access_policy_association.admin_user,
  ]
}

# Seção IAM do External DNS — Role e Policy
resource "aws_iam_role" "external_dns" {
  name = "external_dns"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRoleWithWebIdentity"
      Effect = "Allow"
      Principal = {
        Federated = aws_iam_openid_connect_provider.kubernetes.arn
      }
      Condition = {
        StringEquals = {
          "${local.eks_oidc_url}:aud" = "sts.amazonaws.com"
          "${local.eks_oidc_url}:sub" = "system:serviceaccount:external-dns:external-dns"
        }
      }
    }]
  })
}

resource "aws_iam_policy" "external_dns" {
  name        = "ExternalDNSIAMPolicy"
  description = "IAM policy for External DNS"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets",
          "route53:ListTagsForResources",
        ]
        Resource = ["arn:aws:route53:::hostedzone/*"]
      },
      {
        Effect   = "Allow"
        Action   = ["route53:ListHostedZones"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "external_dns" {
  policy_arn = aws_iam_policy.external_dns.arn
  role       = aws_iam_role.external_dns.name
}
```

### Route 53 e Validação de Certificado (ACM)

O **Route 53** é o serviço de DNS gerenciado da Amazon, escalável e altamente disponível, com vários casos de uso (registro de domínios, _hosted zones_, _health checks_, _traffic flow_ e _VPC resolvers_).

A configuração do Route 53 e a delegação dos 4 registros `NS` no Cloudflare são pré-requisitos para o External DNS funcionar com Route 53. Embora eu tenha feito o processo manual no painel (criando 4 registros do tipo `NS` em modo _DNS only_ apontando para os _nameservers_ da AWS), tudo isso também pode ser automatizado via Terraform.

No repositório, os arquivos de referência estão em `examples/route53-acm/` (`aws-acm.tf.example` e `data.hosted-zone.tf.example`) — basta remover o `.example` caso sua conta seja _pay-as-you-go_.

![Route 53 e Delegação via Cloudflare](assets/06-route53-cloudflare-delegation.svg)

Após rodar o `terraform apply`, o Terraform cria o registro `CNAME` de validação no Route 53 e aguarda até o certificado no **AWS Certificate Manager (ACM)** ficar com o status **`Issued`** (validado):

![Validação DNS automática do ACM no Route 53](assets/07-acm-dns-validation.svg)

```hcl
resource "aws_acm_certificate" "this" {
  domain_name       = var.custom_domain
  validation_method = "DNS"
}

resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.this.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = data.aws_route53_zone.this.zone_id
}

resource "aws_acm_certificate_validation" "this" {
  certificate_arn         = aws_acm_certificate.this.arn
  validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]
}
```

---

## Karpenter — Auto Scaling

O **Karpenter** é o autoscaler mais utilizado no mercado — tratado por muitos como o melhor quando o assunto é EKS. Uma característica forte é a redução de custo, já que ele foi desenhado especificamente para o EKS (embora existam iniciativas da comunidade para adaptá-lo a outras clouds).

O **Cluster Autoscaler** (nativo do Kubernetes) é mais simples, mas não oferece a mesma flexibilidade de escolha de máquinas que o Karpenter.

![Escala sem Karpenter (ASG fixo)](assets/08-sem-karpenter.svg)

![Escala com Karpenter (sob medida)](assets/09-com-karpenter.svg)

O Karpenter provisiona os recursos conforme os Pods pendentes: ele observa o _scheduler_, vê quais Pods estão aguardando agendamento, calcula quanto de CPU e memória eles precisam e escolhe o tipo de instância ideal diretamente na **API do EC2**. Assim não ficamos presos a um único tipo de máquina — podemos ter uma `t3.xlarge` rodando ao lado de uma `t3.small` no mesmo cluster, gerando uma economia bem relevante sem desperdício de capacidade.

Configurar e refinar o Karpenter exige estudo (hoje com LLM fica bem mais fácil, código é barato), pois existem dezenas de combinações possíveis (alocação por cluster, node group, namespace etc.). Em média, ele leva cerca de **90 segundos** para provisionar um novo nó, desde a solicitação até a inicialização dos Pods padrão (incluindo os de observabilidade).

### Classes de QoS (Quality of Service)

Para provisionar corretamente as instâncias EC2, o Karpenter depende do conceito de **QoS** do Kubernetes. Ao rodar `kubectl describe pod`, vemos o campo `QoS Class`, que pode assumir 3 valores conforme a configuração de `requests` e `limits`:

- **Burstable:** `request` é menor que `limit`.
- **Guaranteed:** `request` é igual a `limit`.
- **Best Effort:** nem `request` nem `limit` especificados.

Devemos evitar **Best Effort**: pare e pense — se o Karpenter precisa saber o mínimo e o máximo que o Pod consome para calcular a máquina ideal, como ele vai dimensionar um Pod sem especificação?

![Classes QoS e gatilho do Karpenter](assets/10-qos-classes-karpenter.svg)

Além do Karpenter, o QoS também define a ordem de evicção no Kubernetes: em um cenário com 5 nós onde 2 caem e não há recurso suficiente nos nós restantes, o `kubelet` começa encerrando os Pods `Best Effort` para dar lugar aos demais; se ainda não bastar, passa para os `Burstable`, preservando os `Guaranteed` por último.

### CRD — Custom Resource Definition

CRDs são recursos Kubernetes customizados criados por terceiros — uma forma de ensinar novos tipos de objetos que não existem na instalação padrão. Sozinho, um CRD é apenas um endpoint na API do Kubernetes com persistência no `etcd`; para ganhar vida, ele trabalha em dupla com um **Controller** (também chamado de **Operator**).

No **Karpenter v1+**, existem 3 CRDs principais:

- **NodePool:** dita as regras de negócio de agendamento dos Pods, focando nas necessidades do Kubernetes (tipos de instância, zonas de disponibilidade, arquitetura `amd64`/`arm64`, modelo de compra `spot` ou `on-demand`). É possível priorizar instâncias **Spot** (e até definir janelas de horário). Muita gente fica cismada com Spot, mas a AWS avisa o Karpenter com cerca de **2 minutos de antecedência**, dando tempo para subir outra instância e migrar os Pods — ótimo para _dev_, _staging_ e cenários _low-budget_ (em produção, vale avaliar o perfil da aplicação).
- **EC2NodeClass:** cuida da infraestrutura real na AWS em volta da instância (AMI, tamanho/tipo de armazenamento, subnets, security groups etc.).
- **NodeClaim:** recurso efêmero gerado pelo Karpenter (analogia: `Deployment → Pod`, `NodePool → NodeClaim`). Quando decide que precisa de uma nova máquina, o Karpenter cria um `NodeClaim`, que armazena o ID da instância EC2 provisionada; quando decide removê-la (por ficar vazia ou expirar o tempo de vida), deleta o `NodeClaim`, faz o _drain_ seguro dos Pods, encerra a instância na AWS e limpa o nó do cluster. Assim que o `kubelet` sobe na instância, o objeto `Node` fica amarrado ao `NodeClaim`.

Na instalação via Helm, o Karpenter é dividido em dois charts: `karpenter-crd` e `karpenter`. Sempre que for atualizar, atualize os **CRDs primeiro** para não quebrar o controller.

> Como este foi meu primeiro contato com o Karpenter, mantive o feijão com arroz no repositório seguindo o _free tier_, deixando configurações mais avançadas para explorar depois que mudar a modalidade da minha conta AWS.

---

## AWS WAF — Web Application Firewall

Serviço gerenciado de firewall de aplicações web que protege sites, APIs e aplicações contra explorações e ataques na **camada 7 (HTTP/HTTPS)**. Funciona como um filtro na frente da aplicação, inspecionando, monitorando, limitando bots ou bloqueando requisições antes que o tráfego chegue aos servidores.

A **AWS Web ACL** é a lista ordenada de regras que forma uma pipeline de inspeção. Ela pode ser anexada ao CloudFront ou diretamente ao ALB por meio de uma _annotation_ no manifesto do `Ingress`.

Na pipeline, podemos usar ações como `Count`, `Block` e `Allow`:
- **Escala de prioridade:** quanto menor o número, maior a prioridade (`1` roda primeiro; `99` roda por último).
- **Padrão arquitetural adotado:** manter as regras anteriores em modo `Count` apenas para etiquetar comportamentos suspeitos e centralizar o bloqueio em uma regra final (`99-CustomForbiddenResponse`). Essa é uma boa prática recomendada pela própria AWS para padronizar respostas HTTP (como um JSON `403` customizado) sem duplicar configuração em várias regras.
- **Regra consolidada (penúltima — prioridade `98`):** também em modo `Count`, captura o namespace de labels das regras gerenciadas da AWS (`awswaf:managed:aws:`) e aplica a nossa label customizada, garantindo que todas as métricas cheguem organizadas ao **CloudWatch**.

![Pipeline de regras do AWS WAFv2 e orçamento WCU](assets/11-waf-pipeline.svg)

**Custos e capacidade (WCU):**
- **Web ACL:** 5$ trumps fixos /mês + uso proporcional por hora ativa e volume de requisições.
- **Regras customizadas:** 1 trump /mês por regra criada, mesmo sem tráfego.
- **AWS Managed Rules:** não cobram taxa fixa por regra (diferente das customizadas), mas consomem **WCU** (_Web ACL Capacity Unit_), a unidade que a AWS usa para medir o custo computacional de cada regra.
- Cada Web ACL inclui **1.500 WCUs** por padrão. É possível solicitar aumento de quota para até **5.000 WCUs**, mas o custo escala bastante — vale avaliar se compensa.

---

## Amazon Managed Prometheus e Grafana

Para observabilidade, temos duas abordagens: manter Prometheus e Grafana dentro do próprio cluster (via CRDs) ou usar os serviços gerenciados da AWS.

- **Prometheus:** ingestão e armazenamento de métricas.
- **Grafana:** visualização das métricas em dashboards e alertas.

Rodar tudo dentro do cluster pode sair mais barato, mas traz um grande peso operacional (armazenamento, upgrades, alta disponibilidade — e se o cluster cair, você fica sem monitoramento justamente quando mais precisa). Com **Amazon Managed Prometheus (AMP)** e **Amazon Managed Grafana (AMG)**, reduzimos drasticamente o _overhead_ de gestão, deixando disponibilidade, armazenamento e segurança com a AWS.

A coleta nos nós é feita pelo **Node Exporter**, instalado via _add-on_ como `DaemonSet` (um Pod em cada nó do cluster).

### EKS Scraper

Recurso **agentless** que coleta as métricas do Node Exporter e envia para o Managed Prometheus. Ele não sobe instâncias EC2 nem Pods no cluster: anexa **ENIs gerenciadas** dentro de subnets privadas dedicadas à observabilidade (exigindo ao menos **duas Zonas de Disponibilidade**).

O funcionamento acontece em duas chamadas distintas, 100% na rede interna da VPC:
1. Pelo **endpoint privado da API do EKS**, o Scraper faz o _Service Discovery_ (descobre Nodes, Pods e Services do cluster).
2. A coleta em **`/metrics`** vai direto nos **IPs privados dos Worker Nodes ou Pods** (ex.: `http://IP-DO-NODE:9100/metrics`).

Quanto ao **RBAC**, se o cluster usa o modo de autenticação recomendado pela AWS (`API_AND_CONFIG_MAP`), a própria AWS cuida da configuração automaticamente. Só costuma falhar se a Service Account/IAM que provisiona o recurso não tiver permissões suficientes ou se o cluster for legado sem o modo de autenticação novo.

![Observabilidade com Node Exporter, EKS Scraper, AMP e AMG](assets/12-monitoring-scraper-amp-amg.svg)

### Grafana Workspace

```hcl
resource "aws_grafana_workspace" "this" {
  account_access_type      = "CURRENT_ACCOUNT" # Conta proprietária do recurso
  authentication_providers = ["AWS_SSO"]       # Método de login no Grafana
  permission_type          = "SERVICE_MANAGED" # Permissões internas dos dashboards no Grafana
  role_arn                 = aws_iam_role.grafana.arn
}
```

Para não haver confusão nesse bloco: o parâmetro `permission_type` não tem a ver com permissões de IAM, mas sim com os papéis de acesso dentro dos dashboards do Grafana (leitura, admin etc.). O valor `SERVICE_MANAGED` indica que usaremos os perfis pré-prontos gerenciados pela AWS. Já `account_access_type = "CURRENT_ACCOUNT"` define que o Grafana gerencia recursos da minha própria conta.

> **Atenção a custos:** o Amazon Managed Grafana **não** faz parte do _free tier_ (exige conta paga) e é cobrado mensalmente por cada usuário ativo — tome cuidado ao utilizar em ambientes de estudo.