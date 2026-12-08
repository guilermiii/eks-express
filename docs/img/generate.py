#!/usr/bin/env python3
"""Gera os diagramas SVG animados do README (python3 generate.py)."""
import os
OUT = os.path.dirname(os.path.abspath(__file__))
COL = {
 'ok':  ('#ecfdf5', '#10b981', '#065f46', ''),
 'plan':('#fff7ed', '#f97316', '#9a3412', 'stroke-dasharray="7 5"'),
 'iac': ('#f5f3ff', '#8b5cf6', '#4c1d95', ''),
 'net': ('#eff6ff', '#3b82f6', '#1e3a8a', ''),
 'priv':('#f0fdfa', '#14b8a6', '#134e4a', ''),
 'pub': ('#fefce8', '#eab308', '#713f12', ''),
}
STYLE = '''<style>
text{font-family:Inter,"Segoe UI",Helvetica,Arial,sans-serif}
.t{font-size:17px;font-weight:600}.s{font-size:12.5px;opacity:.75}
.g{font-size:14px;font-weight:700;letter-spacing:.08em;fill:#64748b}
.flow{fill:none;stroke-width:2.4;stroke-linecap:round;stroke-dasharray:3 9;animation:fl 1.1s linear infinite}
.irsa{stroke:#8b5cf6}.main{stroke:#10b981}.soft{stroke:#94a3b8}.pl{stroke:#f97316}
@keyframes fl{to{stroke-dashoffset:-12}}
.pulse{animation:pu 2.6s ease-in-out infinite}
@keyframes pu{0%,100%{opacity:1}50%{opacity:.55}}
</style>'''
DEFS = '''<defs>
<filter id="sh" x="-10%" y="-10%" width="120%" height="140%"><feDropShadow dx="0" dy="3" stdDeviation="4" flood-color="#0f172a" flood-opacity=".10"/></filter>
<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#f1f5f9"/></linearGradient>
</defs>'''

class Svg:
    def __init__(s, w, h, title):
        s.w, s.h, s.p, s.n = w, h, [], {}
        s.title = title
    def group(s, x, y, w, h, label, color='#cbd5e1', right=False):
        s.p.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="22" fill="#ffffffcc" stroke="{color}" stroke-width="1.5"/>')
        s.p.append(f'<text class="g" x="{x+w-22 if right else x+22}" y="{y+30}"'+(' text-anchor="end"' if right else '')+f'>{label.upper()}</text>')
    def node(s, id, x, y, w, h, title, sub, kind):
        f, st, tx, dash = COL[kind]
        s.n[id] = (x, y, w, h)
        cls = ' class="pulse"' if kind == 'plan' else ''
        s.p.append(f'<g{cls}><rect x="{x}" y="{y}" width="{w}" height="{h}" rx="14" fill="{f}" stroke="{st}" stroke-width="2" {dash} filter="url(#sh)"/>')
        if sub:
            s.p.append(f'<text class="t" x="{x+w/2}" y="{y+h/2-3}" text-anchor="middle" fill="{tx}">{title}</text>')
            s.p.append(f'<text class="s" x="{x+w/2}" y="{y+h/2+16}" text-anchor="middle" fill="{tx}">{sub}</text></g>')
        else:
            s.p.append(f'<text class="t" x="{x+w/2}" y="{y+h/2+6}" text-anchor="middle" fill="{tx}">{title}</text></g>')
    def pt(s, id, side):
        x, y, w, h = s.n[id]
        return {'r':(x+w,y+h/2),'l':(x,y+h/2),'t':(x+w/2,y),'b':(x+w/2,y+h)}[side]
    def edge(s, a, sa, b, sb, cls='soft', label=None, bend=None):
        (x1,y1),(x2,y2) = s.pt(a,sa), s.pt(b,sb)
        if bend: c = bend
        elif sa in 'rl': dx=(x2-x1)/2; c=f'{x1+dx},{y1} {x2-dx},{y2}'
        else: dy=(y2-y1)/2; c=f'{x1},{y1+dy} {x2},{y2-dy}'
        d = f'M{x1},{y1} C{c} {x2},{y2}'
        s.p.append(f'<path d="{d}" class="flow {cls}"/>')
        if label:
            s.p.append(f'<text class="s" x="{(x1+x2)/2}" y="{(y1+y2)/2-6}" text-anchor="middle" fill="#6d28d9" style="font-weight:600">{label}</text>')
    def save(s, name):
        body = f'<g transform="translate(0,{getattr(s,"dy",0)})">'+'\n'.join(s.p)+'</g>'
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {s.w} {s.h}" width="{s.w}" height="{s.h}">'
               f'<title>{s.title}</title>{STYLE}{DEFS}<rect width="{s.w}" height="{s.h}" fill="url(#bg)"/>'
               f'<text x="40" y="52" style="font-size:26px;font-weight:700;fill:#0f172a">{s.title}</text>\n{body}\n</svg>')
        open(os.path.join(OUT, name), 'w').write(svg)

def legend(s, x, y):
    for i,(k,l) in enumerate([('ok','Implementado'),('plan','Opcional / Ref.'),('iac','IaC')]):
        f,st,_,d = COL[k]
        s.p.append(f'<rect x="{x+i*170}" y="{y}" width="26" height="18" rx="5" fill="{f}" stroke="{st}" stroke-width="2" {d}/>')
        s.p.append(f'<text class="s" x="{x+i*170+36}" y="{y+14}" fill="#334155" style="opacity:1;font-size:14px">{l}</text>')

# ---------------- Arquitetura ----------------
a = Svg(1500, 900, 'EKS Express — Arquitetura')
legend(a, 900, 33)
a.node('TF', 40, 330, 110, 80, 'Terraform', 'IaC', 'iac')
a.group(190, 80, 270, 780, 'Entrada e borda')
a.node('DNS', 215, 130, 220, 80, 'DNS', 'Cloudflare ativo / Route 53 ref.', 'ok')
a.node('ELB', 215, 290, 220, 80, 'Elastic Load Balancer', 'Ingress gerenciado', 'ok')
a.node('WAF', 215, 470, 220, 80, 'AWS WAF', 'Web ACL · modules/security-waf', 'ok')
a.node('ACM', 215, 620, 220, 80, 'Certificate Manager', 'Referência (.example)', 'plan')
a.group(400, 80, 0, 0, '') if False else None
a.group(430+30, 80, 570, 640, 'Amazon EKS  v1.35')
a.node('EKS', 490, 160, 210, 80, 'EKS Control Plane', '', 'ok')
a.node('NODES', 490, 380, 210, 90, 'EC2 Worker Nodes', 'Node Group + Karpenter', 'ok')
a.group(730, 120, 250, 580, 'Add-ons / controllers')
addons = [('METRICS','Metrics Server','Addon','ok'),('KARP','Karpenter','Helm · IRSA','ok'),
          ('EXTDNS','External DNS','Helm','ok'),('ALB','AWS LB Controller','Helm · IRSA','ok'),
          ('CSI','EBS CSI Driver','Addon · IRSA','ok'),('CNI','VPC CNI','Addon padrão','ok'),
          ('NODEEXP','Node Exporter','Addon · modules/monitoring','ok')]
for i,(id,t,sb,k) in enumerate(addons):
    a.node(id, 750, 170+i*72, 210, 60, t, sb, k)
a.group(1060, 80, 380, 170, 'Identidade e acesso')
a.node('OIDC', 1090, 130, 320, 80, 'OIDC Provider', 'IAM / IRSA', 'ok')
a.group(1060, 400, 380, 460, 'Observabilidade')
a.node('AMG', 1090, 450, 320, 80, 'Managed Grafana', 'AWS SSO · modules/monitoring', 'ok')
a.node('AMP', 1090, 580, 320, 80, 'Managed Prometheus', 'Scraper EKS · modules/monitoring', 'ok')
a.node('CW', 1090, 730, 320, 80, 'CloudWatch', 'Logs Control Plane &amp; AMP', 'ok')
a.edge('TF','r','DNS','l','irsa')
a.edge('DNS','b','ELB','t','main'); a.edge('ELB','b','WAF','t','main'); a.edge('WAF','b','ACM','t','pl')
a.edge('ELB','r','EKS','l','main'); a.edge('EKS','b','NODES','t','main')
def cy(i): return 170+i*72+30
a.p.append(f'<path d="M715,425 V{cy(0)} M715,425 V{cy(6)}" fill="none" stroke="#cbd5e1" stroke-width="2.4"/>')
a.edge('NODES','r','NODES','r','soft') if False else None
for i,(id,_,_,k) in enumerate(addons):
    a.p.append(f'<path d="M715,{cy(i)} H750" class="flow {"pl" if k=="plan" else "soft"}"/>')
irsa=[1,3,4,2]
a.p.append(f'<path d="M1020,{cy(1)} V{cy(4)} M1020,{cy(1)} V170 H1090" fill="none" stroke="#c4b5fd" stroke-width="2.4"/>')
for i in irsa: a.p.append(f'<path d="M960,{cy(i)} H1020" class="flow irsa"/>')
a.p.append('<path d="M1020,170 H1090" class="flow irsa"/>')
a.p.append('<text class="s" x="1040" y="160" fill="#6d28d9" style="font-weight:700;opacity:1">IRSA</text>')
a.edge('NODES','b','CW','l','soft', bend='595,860 900,860')
a.edge('CW','t','AMP','b','main'); a.edge('AMG','b','AMP','t','main')
a.save('architecture.svg')

# ---------------- Rede ----------------
n = Svg(1300, 1060, 'EKS Express — Topologia de rede')
n.dy=40
n.node('NET',520,35,260,56,'Internet','','net')
n.group(40, 130, 1220, 860, 'AWS Cloud · us-east-1', '#93c5fd')
n.group(70, 175, 1160, 595, 'VPC · 10.0.0.0/24 · 256 IPs', '#60a5fa')
n.node('IGW', 505, 215, 290, 70, 'Internet Gateway', '', 'net')
for i,(az,x) in enumerate([('A',100),('B',680)]):
    n.group(x, 320, 520, 430, f'Availability Zone {az}', right=True)
    sfx = 'a' if i==0 else 'b'
    pub_cidr = '10.0.0.0/27' if i==0 else '10.0.0.64/27'
    priv_cidr = '10.0.0.32/27' if i==0 else '10.0.0.96/27'
    obs_cidr = '10.0.0.128/27' if i==0 else '10.0.0.160/27'
    n.node(f'PUB{i}', x+25, 360, 220, 95, 'Public subnet', pub_cidr, 'pub')
    n.node(f'NAT{i}', x+275, 365, 220, 85, f'NAT Gateway 1{sfx}', '+ Elastic IP', 'net')
    n.node(f'PRIV{i}', x+25, 495, 470, 95, 'Private subnet (EKS nodes)', f'{priv_cidr} · Purpose=eks-express', 'priv')
    n.node(f'OBS{i}', x+25, 625, 470, 95, 'Private Observability subnet', f'{obs_cidr} · Purpose=Observability', 'ok')
n.group(70, 790, 1160, 170, 'Route tables')
n.node('RTPUB', 100, 835, 540, 95, 'Public route table', '10.0.0.0/24 → local  ·  0.0.0.0/0 → igw', 'pub')
n.node('RTPRIV', 660, 835, 540, 95, 'Private route table (EKS + Observability)', '10.0.0.0/24 → local  ·  0.0.0.0/0 → nat-gateway', 'priv')
n.edge('NET','b','IGW','t','main'); n.edge('IGW','b','PUB0','t','main'); n.edge('IGW','b','PUB1','t','main')
for i in (0,1):
    n.edge(f'PUB{i}','r',f'NAT{i}','l','main'); n.edge(f'NAT{i}','b',f'PRIV{i}','t','main')
    n.edge(f'PRIV{i}','b',f'OBS{i}','t','soft')
n.save('network.svg')
print('ok')
