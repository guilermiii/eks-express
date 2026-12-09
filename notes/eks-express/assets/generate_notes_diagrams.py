#!/usr/bin/env python3
"""
Gera os 14 diagramas SVG em estilo canvas moderno, clean e interativo (zoom/pan)
para as anotações de estudo em notes/eks-express/Amazon Elastic Kubernetes Service.md.

Uso: python3 notes/eks-express/assets/generate_notes_diagrams.py
"""
import os
from xml.sax.saxutils import escape

OUT = os.path.dirname(os.path.abspath(__file__))

STYLE = """<style>
  svg { cursor: grab; user-select: none; }
  svg.grabbing { cursor: grabbing; }
  text { font-family: Inter, "DejaVu Sans", "Segoe UI", Arial, sans-serif; }
  .h1 { font-size: 23px; font-weight: 700; fill: #0f172a; }
  .sub { font-size: 13px; fill: #64748b; }
  .grp-lbl { font-size: 11px; font-weight: 700; letter-spacing: 0.09em; fill: #64748b; }
  .t { font-size: 15px; font-weight: 700; }
  .s { font-size: 12px; opacity: 0.85; }
  .mono { font-family: "DejaVu Sans Mono", ui-monospace, monospace; font-size: 12px; }
  .badge-t { font-size: 11px; font-weight: 700; }
  .hint { font-size: 10.5px; fill: #94a3b8; }
  .card { transition: filter 0.18s ease, transform 0.18s ease; }
  .card:hover { filter: url(#sh-hover); }
  .flow { fill: none; stroke-width: 2.3; stroke-linecap: round; stroke-dasharray: 6 7; animation: fl 1.2s linear infinite; }
  .solid { fill: none; stroke-width: 2.2; stroke-linecap: round; }
  @keyframes fl { to { stroke-dashoffset: -13; } }
</style>"""

DEFS = """<defs>
  <pattern id="dots" width="20" height="20" patternUnits="userSpaceOnUse">
    <circle cx="2" cy="2" r="1.15" fill="#cbd5e1" opacity="0.65"/>
  </pattern>
  <filter id="sh" x="-8%" y="-10%" width="116%" height="128%">
    <feDropShadow dx="0" dy="3" stdDeviation="4" flood-color="#0f172a" flood-opacity="0.07"/>
  </filter>
  <filter id="sh-hover" x="-10%" y="-12%" width="120%" height="134%">
    <feDropShadow dx="0" dy="6" stdDeviation="7" flood-color="#0f172a" flood-opacity="0.14"/>
  </filter>
  <marker id="arr-slate" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
    <path d="M 1 1.5 L 8.5 5 L 1 8.5 z" fill="#475569"/>
  </marker>
  <marker id="arr-emerald" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
    <path d="M 1 1.5 L 8.5 5 L 1 8.5 z" fill="#10b981"/>
  </marker>
  <marker id="arr-blue" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
    <path d="M 1 1.5 L 8.5 5 L 1 8.5 z" fill="#2563eb"/>
  </marker>
  <marker id="arr-indigo" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
    <path d="M 1 1.5 L 8.5 5 L 1 8.5 z" fill="#6366f1"/>
  </marker>
  <marker id="arr-amber" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
    <path d="M 1 1.5 L 8.5 5 L 1 8.5 z" fill="#d97706"/>
  </marker>
  <marker id="arr-rose" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
    <path d="M 1 1.5 L 8.5 5 L 1 8.5 z" fill="#e11d48"/>
  </marker>
</defs>"""

ZOOM_SCRIPT = """<script><![CDATA[
(function(){
  const svg = document.currentScript.ownerSVGElement;
  if (!svg) return;
  const orig = svg.getAttribute('viewBox').split(' ').map(Number);
  let vb = [...orig], dragging = false, start = {x:0, y:0};
  const setVB = () => svg.setAttribute('viewBox', vb.map(n => n.toFixed(1)).join(' '));
  svg.addEventListener('wheel', e => {
    e.preventDefault();
    const r = svg.getBoundingClientRect();
    const mx = (e.clientX - r.left) / r.width;
    const my = (e.clientY - r.top) / r.height;
    const f = e.deltaY > 0 ? 1.12 : 0.89;
    const nw = Math.min(orig[2]*2.2, Math.max(orig[2]*0.3, vb[2]*f));
    const nh = Math.min(orig[3]*2.2, Math.max(orig[3]*0.3, vb[3]*f));
    vb[0] += (vb[2] - nw) * mx;
    vb[1] += (vb[3] - nh) * my;
    vb[2] = nw; vb[3] = nh;
    setVB();
  }, {passive: false});
  svg.addEventListener('mousedown', e => { dragging = true; svg.classList.add('grabbing'); start = {x: e.clientX, y: e.clientY}; });
  window.addEventListener('mousemove', e => {
    if (!dragging) return;
    const r = svg.getBoundingClientRect();
    vb[0] -= (e.clientX - start.x) * (vb[2] / r.width);
    vb[1] -= (e.clientY - start.y) * (vb[3] / r.height);
    start = {x: e.clientX, y: e.clientY};
    setVB();
  });
  window.addEventListener('mouseup', () => { dragging = false; svg.classList.remove('grabbing'); });
  svg.addEventListener('dblclick', () => { vb = [...orig]; setVB(); });
})();
]]></script>"""

PALETTE = {
    "emerald": ("#ecfdf5", "#10b981", "#065f46"),
    "blue":    ("#eff6ff", "#3b82f6", "#1e3a8a"),
    "indigo":  ("#eef2ff", "#6366f1", "#312e81"),
    "amber":   ("#fffbeb", "#f59e0b", "#78350f"),
    "rose":    ("#fff1f2", "#f43f5e", "#881337"),
    "teal":    ("#f0fdfa", "#14b8a6", "#134e4a"),
    "slate":   ("#ffffff", "#94a3b8", "#1e293b"),
    "purple":  ("#faf5ff", "#a855f7", "#581c87"),
}


class Canvas:
    def __init__(self, w, h, title, subtitle=""):
        self.w, self.h = w, h
        self.title, self.subtitle = title, subtitle
        self.items = []

    def group(self, x, y, w, h, label, stroke="#cbd5e1", fill="#ffffffcc", dashed=False):
        dash = ' stroke-dasharray="6 5"' if dashed else ""
        self.items.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="18" fill="{fill}" stroke="{stroke}" stroke-width="1.6"{dash}/>'
        )
        if label:
            self.items.append(f'<text class="grp-lbl" x="{x+16}" y="{y+24}">{escape(label.upper())}</text>')

    def box(self, x, y, w, h, title, sub="", color="slate", dashed=False, badge=None):
        fill, stroke, tx = PALETTE[color]
        dash = ' stroke-dasharray="6 4"' if dashed else ""
        parts = [
            f'<g class="card" filter="url(#sh)">',
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="13" fill="{fill}" stroke="{stroke}" stroke-width="2"{dash}/>',
        ]
        if badge:
            parts.append(f'<circle cx="{x+18}" cy="{y+18}" r="12" fill="{stroke}"/>')
            parts.append(f'<text class="badge-t" x="{x+18}" y="{y+22}" text-anchor="middle" fill="#ffffff">{escape(str(badge))}</text>')
        if isinstance(sub, list):
            parts.append(f'<text class="t" x="{x+w/2}" y="{y+28}" text-anchor="middle" fill="{tx}">{escape(title)}</text>')
            for i, ln in enumerate(sub):
                parts.append(f'<text class="s" x="{x+w/2}" y="{y+49+i*18}" text-anchor="middle" fill="{tx}">{escape(ln)}</text>')
        elif sub:
            parts.append(f'<text class="t" x="{x+w/2}" y="{y+h/2-4}" text-anchor="middle" fill="{tx}">{escape(title)}</text>')
            parts.append(f'<text class="s" x="{x+w/2}" y="{y+h/2+15}" text-anchor="middle" fill="{tx}">{escape(sub)}</text>')
        else:
            parts.append(f'<text class="t" x="{x+w/2}" y="{y+h/2+5}" text-anchor="middle" fill="{tx}">{escape(title)}</text>')
        parts.append("</g>")
        self.items.append("\n".join(parts))

    def pill(self, x, y, w, h, text, color="emerald"):
        fill, stroke, tx = PALETTE[color]
        self.items.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{h/2}" fill="{fill}" stroke="{stroke}" stroke-width="1.5"/>'
            f'<text class="badge-t" x="{x+w/2}" y="{y+h/2+4}" text-anchor="middle" fill="{tx}">{escape(text)}</text>'
        )

    def arrow(self, d, color="slate", animated=True, label=None, lx=0, ly=0):
        col_map = {
            "slate": "#475569", "emerald": "#10b981", "blue": "#2563eb",
            "indigo": "#6366f1", "amber": "#d97706", "rose": "#e11d48"
        }
        c = col_map[color]
        cls = "flow" if animated else "solid"
        self.items.append(f'<path d="{d}" class="{cls}" stroke="{c}" marker-end="url(#arr-{color})"/>')
        if label:
            self.items.append(
                f'<rect x="{lx-len(label)*3.7-8}" y="{ly-12}" width="{len(label)*7.4+16}" height="20" rx="6" fill="#ffffff" stroke="#e2e8f0"/>'
                f'<text class="badge-t" x="{lx}" y="{ly+2}" text-anchor="middle" fill="{c}">{escape(label)}</text>'
            )

    def text(self, x, y, txt, cls="s", anchor="start", fill="#334155"):
        self.items.append(f'<text class="{cls}" x="{x}" y="{y}" text-anchor="{anchor}" fill="{fill}">{escape(txt)}</text>')

    def save(self, filename):
        header = [
            f'<rect width="{self.w}" height="{self.h}" fill="#f8fafc"/>',
            f'<rect width="{self.w}" height="{self.h}" fill="url(#dots)"/>',
            f'<text class="h1" x="34" y="42">{escape(self.title)}</text>',
        ]
        if self.subtitle:
            header.append(f'<text class="sub" x="34" y="64">{escape(self.subtitle)}</text>')
        footer = f'<text class="hint" x="{self.w-24}" y="{self.h-14}" text-anchor="end">Scroll: zoom · Arrastar: pan · Duplo-clique: reset</text>'
        svg = (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" width="{self.w}" height="{self.h}">'
            f'<title>{escape(self.title)}</title>{STYLE}{DEFS}\n'
            + "\n".join(header) + "\n"
            + "\n".join(self.items) + "\n"
            + footer + "\n" + ZOOM_SCRIPT + "\n</svg>"
        )
        with open(os.path.join(OUT, filename), "w", encoding="utf-8") as f:
            f.write(svg)


def gen_00_vpc_cni():
    c = Canvas(1080, 480, "Amazon VPC CNI — IPs Diretos da VPC nos Pods", "Sem rede overlay: cada Pod recebe um IP secundário real da ENI da instância EC2")
    c.group(34, 88, 1012, 355, "AWS VPC · 10.0.0.0/24", "#60a5fa")
    c.group(60, 130, 580, 290, "Worker Node EC2 (Subnet Privada)", "#10b981")
    c.box(85, 170, 160, 74, "Pod A", "IP: 10.0.0.41", "emerald")
    c.box(265, 170, 160, 74, "Pod B", "IP: 10.0.0.42", "emerald")
    c.box(445, 170, 170, 74, "Pod C", "IP: 10.0.0.43", "emerald")
    c.box(85, 290, 530, 105, "Amazon VPC CNI · ENI Primária (eth0) + ENIs Secundárias", [
        "IP Primário do Node: 10.0.0.40  |  Pool de IPs Secundários: .41, .42, .43 ...",
        "Atribui IPs diretamente da VPC aos Pods sem encapsulamento (VXLAN/overlay)"
    ], "blue")
    c.arrow("M 165,244 V 290", "emerald")
    c.arrow("M 345,244 V 290", "emerald")
    c.arrow("M 530,244 V 290", "emerald")

    c.group(710, 130, 310, 290, "Outros Recursos na VPC", "#94a3b8")
    c.box(740, 175, 250, 82, "Amazon RDS", "Comunicação direta pelo IP do Pod", "indigo")
    c.box(740, 295, 250, 82, "Instância EC2 / Serviço", "Mesma tabela de rotas da VPC", "teal")
    c.arrow("M 615,320 C 665,320 675,216 740,216", "blue", label="IP real VPC", lx=675, ly=248)
    c.arrow("M 615,345 H 740", "blue")
    c.save("00-vpc-cni-eni.svg")


def gen_01_ebs_dynamic_vs_static():
    c = Canvas(1080, 500, "EBS CSI — Provisionamento Dinâmico vs. Estático", "Em cenários de Autoscaling, o provisionamento dinâmico cria e anexa volumes EBS automaticamente")
    c.group(34, 90, 1012, 370, "Cluster Amazon EKS", "#94a3b8")
    nodes = [
        (64, "Node 01 (Linux VM)", "Pod #01", "Persistent Volume", "EBS Provisionado", "emerald", "OK"),
        (388, "Node 02 (Linux VM)", "Pod #02", "Persistent Volume", "EBS Provisionado", "emerald", "OK"),
        (712, "Node 03 (Novo nó · Scale)", "Pod #03 (Pending)", "PVC aguardando...", "Sem EBS (Estático falha)", "rose", "!"),
    ]
    for x, node, pod, pv, ebs, col, b in nodes:
        c.group(x, 128, 304, 295, node, "#10b981" if col == "emerald" else "#f43f5e")
        c.box(x+22, 162, 260, 56, pod, "", "blue" if col == "emerald" else "amber")
        c.box(x+22, 236, 260, 54, pv, "", "slate")
        c.box(x+22, 310, 260, 62, ebs, "Dinâmico cria e anexa na hora" if col == "emerald" else "Estático exige criação manual", col, badge=b)
        c.arrow(f"M {x+152},218 V 236", "slate", animated=False)
        c.arrow(f"M {x+152},290 V 310", col)
    c.pill(64, 434, 440, 28, "Dinâmico (EBS CSI): cria o volume EBS e anexa ao Pod automaticamente", "emerald")
    c.pill(530, 434, 486, 28, "Estático: Pod fica Pending até um volume EBS existente ser provisionado", "rose")
    c.save("01-ebs-dynamic-vs-static.svg")


def gen_02_pvc_pv_storageclass():
    c = Canvas(1080, 480, "Fluxo de Provisionamento Dinâmico (PVC + StorageClass)", "WaitForFirstConsumer evita custos criando o EBS apenas quando um Pod realmente consome o volume")
    c.box(46, 170, 195, 92, "Pod", "Monta o volume no container", "blue", badge="3")
    c.box(315, 160, 235, 110, "PersistentVolumeClaim", ["Request: 2 GiB", "AccessMode: ReadWriteOnce"], "indigo", badge="2")
    c.box(315, 325, 235, 108, "StorageClass (EBS CSI)", ["Provisioner: ebs.csi.aws.com", "WaitForFirstConsumer"], "amber", badge="1")
    c.box(630, 160, 215, 110, "PersistentVolume", ["Storage: 2 GiB", "AccessMode: ReadWriteOnce"], "emerald", badge="4")
    c.box(890, 170, 155, 92, "Volume EBS", "Volume Attributes", "teal")

    c.arrow("M 241,216 H 315", "blue", label="consome", lx=278, ly=198)
    c.arrow("M 432,270 V 325", "amber", label="usa classe", lx=485, ly=298)
    c.arrow("M 550,216 H 630", "emerald", label="cria PV", lx=590, ly=198)
    c.arrow("M 845,216 H 890", "emerald")
    c.pill(630, 345, 415, 42, "Dica de custo: WaitForFirstConsumer só cria o disco quando o Pod sobe", "emerald")
    c.save("02-pvc-pv-storageclass.svg")


def gen_03_oidc_irsa():
    c = Canvas(1080, 440, "OIDC Provider & IRSA (IAM Role for Service Account)", "Mapeia a identidade do Pod (ServiceAccount) para uma IAM Role com permissões mínimas na AWS")
    c.group(40, 100, 320, 290, "Cluster Amazon EKS", "#3b82f6")
    c.group(68, 145, 264, 215, "Pod (ex: EBS CSI / ALB / Karpenter)", "#60a5fa")
    c.box(94, 205, 212, 92, "Service Account", "Identidade do Pod no K8s", "amber")

    c.box(430, 130, 220, 230, "IAM Identity Provider", ["OpenID Connect (OIDC)", "", "Valida JWT do cluster", "sts:AssumeRoleWithWebIdentity"], "indigo")

    c.group(720, 100, 320, 290, "Conta AWS (IAM)", "#10b981")
    c.group(748, 145, 264, 215, "IAM Role (Trust Policy OIDC)", "#34d399")
    c.box(774, 205, 212, 92, "IAM Policies", "Permissões granulares (EBS, ALB...)", "emerald")

    c.arrow("M 306,251 H 430", "indigo", label="Token OIDC", lx=368, ly=232)
    c.arrow("M 650,251 H 774", "emerald", label="AssumeRole", lx=712, ly=232)
    c.save("03-oidc-irsa.svg")


def gen_04_alb_controller():
    c = Canvas(1120, 500, "AWS Load Balancer Controller — Provisionamento via Helm", "Monitora objetos Ingress no cluster e cria automaticamente o ALB, Listeners, Rules e Target Groups")
    c.box(40, 175, 165, 80, "Ingress", "Manifesto K8s", "blue", badge="2")
    c.box(250, 175, 205, 80, "ALB Controller", "Pod em kube-system (IRSA)", "indigo", badge="1")
    c.box(275, 345, 155, 76, "Helm Chart", "v3.6.3 · eks-charts", "purple")

    c.group(500, 95, 585, 360, "AWS Elastic Load Balancing (ALB)", "#10b981", dashed=True)
    c.box(525, 175, 155, 80, "Application LB", "Provisionado na AWS", "emerald", badge="3")
    c.box(715, 175, 125, 80, "Listener", "HTTPS :443", "teal", badge="4")
    c.box(525, 320, 155, 80, "Routing Rules", "Path / Host rules", "amber", badge="5")
    c.box(885, 135, 175, 95, "x-target-group", "Path: /order → Pods", "blue", dashed=True)
    c.box(885, 295, 175, 95, "y-target-group", "Path: / → Pods", "blue", dashed=True)

    c.arrow("M 352,345 V 255", "indigo", label="instala", lx=392, ly=302)
    c.arrow("M 250,215 H 205", "blue", label="observa", lx=228, ly=240)
    c.arrow("M 455,215 H 525", "emerald", label="cria ALB", lx=490, ly=240)
    c.arrow("M 680,215 H 715", "emerald")
    c.arrow("M 777,255 C 777,295 602,285 602,320", "amber")
    c.arrow("M 680,350 C 800,350 830,182 885,182", "blue")
    c.arrow("M 680,360 H 885", "blue")
    c.save("04-alb-controller-flow.svg")


def gen_05_ingress_routing():
    c = Canvas(1080, 410, "Fluxo de Tráfego: Cliente → ALB → Ingress → Service → Pods", "Como uma requisição externa alcança os containers dentro do cluster EKS")
    c.box(38, 175, 130, 74, "Client", "HTTPS", "slate")
    c.box(215, 168, 195, 88, "ALB (AWS)", "Gerenciado pelo Ingress", "emerald")

    c.group(460, 100, 585, 255, "Cluster Amazon EKS", "#3b82f6")
    c.box(490, 175, 135, 74, "Ingress", "Regras L7", "blue")
    c.box(685, 175, 135, 74, "Service", "ClusterIP / IP", "indigo")
    c.box(885, 135, 130, 62, "Pod #1", "App", "teal")
    c.box(885, 232, 130, 62, "Pod #2", "App", "teal")

    c.arrow("M 168,212 H 215", "emerald")
    c.arrow("M 410,212 H 490", "emerald")
    c.arrow("M 625,212 H 685", "blue", label="rule", lx=655, ly=194)
    c.arrow("M 820,202 C 852,202 852,166 885,166", "indigo")
    c.arrow("M 820,222 C 852,222 852,263 885,263", "indigo")
    c.save("05-ingress-routing.svg")


def gen_06_route53_delegation():
    c = Canvas(1100, 500, "Route 53 & Delegação de Subdomínio via Cloudflare", "Fluxo para delegar uma Public Hosted Zone via registros NS (ou usar External DNS direto no Cloudflare)")
    c.group(34, 92, 325, 365, "1. Domínio Base (Cloudflare)", "#f59e0b")
    c.box(56, 135, 281, 86, "Zona Principal", "seu-dominio.org (DNS only)", "amber")
    c.box(56, 248, 281, 185, "4 Registros NS Criados", [
        "Type: NS  |  Name: eks",
        "ns-xxxx.awsdns-xx.org",
        "ns-xxxx.awsdns-xx.net",
        "ns-xxxx.awsdns-xx.com",
        "ns-xxxx.awsdns-xx.co.uk",
        "Proxy status: DNS only · TTL: Auto"
    ], "slate")

    c.group(395, 92, 330, 365, "2. AWS Route 53 (Hosted Zone)", "#3b82f6")
    c.box(417, 135, 286, 86, "Public Hosted Zone", "eks.seu-dominio.org · Standard", "blue")
    c.box(417, 248, 286, 86, "Recursos do Route 53", ["DNS · Health Checks · Traffic Flow", "Resolvers VPC · Failover"], "indigo")
    c.box(417, 356, 286, 77, "Tag: Project = eks-express", "Descoberta via data source", "teal")

    c.group(760, 92, 305, 365, "3. Integração Terraform", "#10b981")
    c.box(782, 135, 261, 118, "Arquivos .example no Repo", [
        "examples/route53-acm/",
        "• aws-acm.tf.example",
        "• data.hosted-zone.tf.example",
        "(remova .example em conta paga)"
    ], "emerald")
    c.box(782, 285, 261, 148, "Alternativa Free Tier", [
        "External DNS direto no Cloudflare",
        "usando Kubernetes Secret",
        "(CF_API_TOKEN) sem custo de",
        "Hosted Zone no Route 53"
    ], "purple")

    c.arrow("M 337,178 H 417", "amber", label="delega NS", lx=377, ly=160)
    c.arrow("M 703,178 H 782", "blue", label="Terraform", lx=742, ly=160)
    c.save("06-route53-cloudflare-delegation.svg")


def gen_07_acm_validation():
    c = Canvas(1080, 420, "Validação Automática de Certificado TLS (ACM + Route 53)", "Todo o ciclo de emissão e validação DNS automatizado via Terraform (aws_acm_certificate)")
    c.box(40, 155, 220, 115, "aws_acm_certificate", ["domain_name = var.domain", "validation_method = \"DNS\""], "blue", badge="1")
    c.box(315, 155, 245, 115, "aws_route53_record", ["Cria registro CNAME de validação", "na Public Hosted Zone (TTL 60s)"], "indigo", badge="2")
    c.box(615, 155, 235, 115, "acm_certificate_validation", ["Aguarda propagação do CNAME", "e confirma posse do domínio"], "amber", badge="3")
    c.box(900, 155, 145, 115, "Certificado", ["Status: Issued", "RSA 2048 · TLS"], "emerald", badge="4")

    c.arrow("M 260,212 H 315", "blue")
    c.arrow("M 560,212 H 615", "indigo")
    c.arrow("M 850,212 H 900", "emerald")
    c.pill(40, 325, 1005, 36, "Resultado: registro CNAME criado no Route 53 + Certificado ACM com status Issued pronto para o ALB HTTPS", "emerald")
    c.save("07-acm-dns-validation.svg")


def gen_08_sem_karpenter():
    c = Canvas(1080, 460, "Sem Karpenter — Auto Scaling Group / Node Group Fixo", "Ao escalar Pods, o ASG sobe outra máquina do mesmo tipo fixo (t3.xlarge), gerando ociosidade e custo")
    c.pill(40, 92, 410, 32, "$ kubectl scale deploy nginx --replicas 3", "slate")
    c.group(40, 140, 480, 260, "Deployment (3 réplicas · 500Mi cada)", "#3b82f6")
    c.box(62, 185, 136, 95, "Pod #1", "500Mi Mem", "blue", badge="1")
    c.box(212, 185, 136, 95, "Pod #2", "500Mi Mem", "amber", badge="2")
    c.box(362, 185, 136, 95, "Pod #3", "500Mi Mem", "amber", badge="2")
    c.pill(62, 325, 436, 36, "t3.xlarge = 4 vCPU e 16 GiB (muito maior que 1 GiB extra!)", "rose")

    c.group(620, 95, 420, 330, "Cluster EKS · Auto Scaling Group Fixo", "#f43f5e")
    c.box(650, 150, 360, 105, "Worker 02 — t3.xlarge (Novo nó)", ["4 vCPU / 16 GiB provisionados", "para rodar apenas 2 Pods de 500Mi!"], "rose", dashed=True, badge="3")
    c.box(650, 290, 360, 100, "Worker 01 — t3.xlarge (Existente)", "Já alocado com workloads atuais", "slate")

    c.arrow("M 130,280 C 130,365 560,340 650,340", "slate", animated=False)
    c.arrow("M 350,232 H 650", "rose", label="força t3.xlarge", lx=575, ly=214)
    c.save("08-sem-karpenter.svg")


def gen_09_com_karpenter():
    c = Canvas(1080, 460, "Com Karpenter — Provisionamento Sob Medida (Right-Sizing)", "Karpenter calcula o total pendente nos Pods e sobe exatamente a instância ideal (ex: t3.small · Spot)")
    c.pill(40, 92, 410, 32, "$ kubectl scale deploy nginx --replicas 3", "slate")
    c.group(40, 140, 480, 260, "Deployment (3 réplicas · 500Mi cada)", "#10b981")
    c.box(62, 185, 136, 95, "Pod #1", "500Mi Mem", "blue", badge="1")
    c.box(212, 185, 136, 95, "Pod #2", "500Mi Mem", "emerald", badge="2")
    c.box(362, 185, 136, 95, "Pod #3", "500Mi Mem", "emerald", badge="2")
    c.pill(62, 325, 436, 36, "t3.small = 2 vCPU e 2 GiB (sob medida, ~8x mais barata!)", "emerald")

    c.group(620, 95, 420, 330, "Cluster EKS · Karpenter + Node Group", "#10b981")
    c.box(650, 145, 360, 110, "Worker 02 — t3.small (Karpenter)", ["Provisionado direto via API EC2", "Spot/On-Demand · ~90s · Consolida em 1m"], "emerald", badge="3")
    c.group(645, 280, 370, 125, "Node Group Base (ASG)", "#94a3b8")
    c.box(665, 315, 330, 72, "Worker 01 — t3.xlarge", "Workloads base / controllers", "slate")

    c.arrow("M 130,280 C 130,365 560,350 665,350", "slate", animated=False)
    c.arrow("M 350,232 C 520,232 540,200 650,200", "emerald", label="escolhe t3.small", lx=575, ly=198)
    c.save("09-com-karpenter.svg")


def gen_10_qos_classes():
    c = Canvas(1080, 480, "Kubernetes QoS Classes & Gatilho do Karpenter", "Karpenter depende de requests definidos para dimensionar instâncias; Best Effort não aciona escala ideal e é o primeiro a sofrer evicção")
    c.box(50, 115, 290, 145, "Burstable", ["Request &lt; Limit", "Evicção: 2º a ser removido", "Aciona Karpenter (OK)"], "amber")
    c.box(395, 115, 290, 145, "Guaranteed", ["Request == Limit", "Evicção: último a ser removido", "Aciona Karpenter (Ideal)"], "emerald")
    c.box(740, 115, 290, 145, "Best Effort", ["Sem Request e sem Limit", "Evicção: 1º a ser morto pelo kubelet", "Evitar! Karpenter sem referência"], "rose")

    c.box(350, 330, 380, 95, "Karpenter Add Node Trigger", "Calcula vCPU + Memória dos Pods Pending", "indigo")

    c.arrow("M 195,260 L 440,330", "emerald", label="OK", lx=300, ly=292)
    c.arrow("M 540,260 V 330", "emerald", label="OK", lx=565, ly=295)
    c.arrow("M 885,260 L 640,330", "rose", animated=False, label="Evitar", lx=780, ly=292)
    c.save("10-qos-classes-karpenter.svg")


def gen_11_waf_pipeline():
    c = Canvas(1140, 540, "AWS WAFv2 — Pipeline de Regras (Web ACL) & Orçamento WCU", "Regras anteriores rodam em modo Count para etiquetar tráfego suspeito; bloqueio centralizado na prioridade 99 (HTTP 403 JSON)")
    c.box(34, 155, 125, 86, "Tráfego", "HTTP / HTTPS", "blue")

    c.group(190, 95, 735, 250, "Web ACL Pipeline (Prioridade 1 → 99)", "#6366f1")
    c.box(210, 145, 145, 110, "00-Country", ["Prioridade: 1", "Ação: Count", "Geo != BR"], "amber")
    c.box(380, 145, 185, 110, "5 Managed Rules", ["Prioridades: 2 a 6", "Ação: Count", "IP · SQLi · Bot · Common"], "teal")
    c.box(590, 145, 155, 110, "98-Flagger", ["Prioridade: 98", "Ação: Count", "Label custom"], "indigo")
    c.box(770, 145, 135, 110, "99-Block", ["Prioridade: 99", "Ação: Block", "HTTP 403 JSON"], "rose")

    c.box(965, 135, 145, 65, "ALB / EKS", "Default: Allow", "emerald")
    c.box(965, 240, 145, 65, "403 Forbidden", "JSON Custom", "rose")

    c.arrow("M 159,198 H 210", "blue")
    c.arrow("M 355,200 H 380", "amber")
    c.arrow("M 565,200 H 590", "indigo")
    c.arrow("M 745,200 H 770", "rose")
    c.arrow("M 905,180 H 965", "emerald")
    c.arrow("M 905,220 C 935,220 935,272 965,272", "rose")

    # Bottom info cards: CloudWatch + WCU budget
    c.box(34, 380, 480, 120, "Amazon CloudWatch & Custos", [
        "Métricas e Sampled Requests ativados em todas as regras",
        "Web ACL: US$ 5/mês · Regra customizada: US$ 1/mês",
        "AWS Managed Rules: sem taxa fixa (inclusas até 1.500 WCUs)"
    ], "slate")
    c.group(545, 380, 565, 120, "Capacidade da Web ACL (Limite Padrão: 1.500 WCUs)", "#10b981")
    c.items.append('<rect x="570" y="422" width="515" height="20" rx="10" fill="#e2e8f0"/>')
    c.items.append('<rect x="570" y="422" width="380" height="20" rx="10" fill="#10b981"/>')
    c.text(570, 464, "Consumo típico (Managed + Custom) dentro dos 1.500 WCUs inclusos", cls="s", fill="#065f46")
    c.text(570, 484, "Quota expansível até 5.000 WCUs sob solicitação (custo adicional)", cls="s", fill="#64748b")
    c.save("11-waf-pipeline.svg")


def gen_12_monitoring():
    c = Canvas(1120, 460, "Observabilidade Gerenciada — Node Exporter, EKS Scraper, AMP e AMG", "Coleta agentless via ENIs nas subnets privadas de observabilidade (2 AZs) sem sair da rede interna da VPC")
    c.group(34, 96, 405, 315, "Cluster Amazon EKS (Subnets Privadas)", "#3b82f6")
    c.box(58, 145, 155, 86, "EKS Control Plane", "Endpoint privado API", "blue")
    c.box(252, 145, 165, 86, "Worker Nodes", "EC2 (2+ AZs)", "teal")
    c.box(110, 280, 260, 96, "Prometheus Node Exporter", ["EKS Add-on (DaemonSet)", "Expõe :9100/metrics por nó"], "amber")

    c.group(475, 96, 250, 315, "Subnets de Observabilidade", "#10b981", dashed=True)
    c.box(498, 175, 204, 155, "EKS Scraper", ["Agentless (sem Pods/EC2)", "Anexa ENIs gerenciadas", "1. Service Discovery na API", "2. Scrape /metrics a cada 30s"], "indigo")

    c.group(760, 96, 325, 315, "Serviços Gerenciados AWS", "#f59e0b")
    c.box(785, 140, 275, 100, "Amazon Managed Prometheus", ["Ingestão & Armazenamento", "Logs → CloudWatch"], "rose")
    c.box(785, 280, 275, 100, "Amazon Managed Grafana", ["Dashboards & Alertas", "Login AWS SSO · VPC Privada"], "amber")

    c.arrow("M 213,188 H 252", "blue")
    c.arrow("M 334,231 V 280", "amber")
    c.arrow("M 498,225 C 460,225 460,328 370,328", "indigo", label="scrape :9100", lx=435, ly=312)
    c.arrow("M 702,240 C 745,240 745,190 785,190", "rose", label="envia", lx=745, ly=178)
    c.arrow("M 922,280 V 240", "amber", label="consulta PromQL", lx=985, ly=262)
    c.save("12-monitoring-scraper-amp-amg.svg")


def gen_13_terraform_deps():
    c = Canvas(1080, 710, "Hierarquia de Dependências Anti-Race Condition no Terraform", "Ordem lógica de Apply (de cima para baixo) e Safe Destroy (de baixo para cima) evitando 401 Unauthorized e ALB órfão")
    # Side flow arrows
    c.arrow("M 62,120 V 625", "blue", label="APPLY", lx=62, ly=106)
    c.arrow("M 1018,625 V 120", "amber", label="DESTROY", lx=1018, ly=106)

    tiers = [
        (105, "Tier 1 · Rede (VPC)", "Public & Private Subnets · IGW · NAT Gateways · Tags ELB/Karpenter", "teal"),
        (215, "Tier 2 · EKS Control Plane", "aws_eks_cluster · IAM Cluster Role · OIDC Provider", "blue"),
        (325, "Tier 3 · Acesso & Compute Plane", "aws_eks_access_entry (Admin Policy) + Managed Node Group (Workers)", "indigo"),
        (435, "Tier 4 · Recursos Kubernetes Core", "Namespace (external-dns) + Kubernetes Secret (Cloudflare API Token)", "purple"),
        (545, "Tier 5 · Controllers & Add-ons", "AWS Load Balancer Controller · External DNS · EBS CSI · Metrics Server · Ingress", "emerald"),
    ]
    for i, (y, title, sub, col) in enumerate(tiers):
        c.box(135, y, 810, 74, title, sub, col, badge=str(i+1))
        if i < len(tiers) - 1:
            c.arrow(f"M 540,{y+74} V {y+110}", "slate", animated=False, label="depends_on", lx=615, ly=y+93)

    c.pill(135, 634, 810, 28, "Regra de ouro no destroy: rode kubectl delete nos Ingress ANTES do terraform destroy para não deixar ALB/ENIs órfãos!", "rose")
    c.save("13-terraform-dependencies.svg")


def main():
    gen_00_vpc_cni()
    gen_01_ebs_dynamic_vs_static()
    gen_02_pvc_pv_storageclass()
    gen_03_oidc_irsa()
    gen_04_alb_controller()
    gen_05_ingress_routing()
    gen_06_route53_delegation()
    gen_07_acm_validation()
    gen_08_sem_karpenter()
    gen_09_com_karpenter()
    gen_10_qos_classes()
    gen_11_waf_pipeline()
    gen_12_monitoring()
    gen_13_terraform_deps()
    print("Generated 14 clean canvas interactive SVG diagrams in", OUT)


if __name__ == "__main__":
    main()
