# Cloudário: deploy numa VM com domínio e HTTPS

Este kit coloca o Cloudário no ar numa VM Linux (Ubuntu) com **nginx** e **HTTPS grátis (Let's Encrypt)**.
Funciona em qualquer nuvem: AWS, Azure, Google Cloud, Oracle, DigitalOcean etc.

```
cloudario/
├── site/index.html                 o jogo (arquivo único)
└── deploy/
    ├── setup.sh                    instala nginx, publica o site e emite o HTTPS
    ├── update.sh                   atualiza o site a partir do seu computador
    └── nginx-cloudario.conf        configuração do nginx (gzip, cache, segurança, /health)
```

---

## 1. Escolha e registre o domínio

- Para `.com.br`, registre direto no **registro.br** (cerca de R$ 40/ano). Para `.com`, `.app` ou `.dev`, use outra registradora (Cloudflare, Porkbun, Namecheap…).
- Ideias de nome para pesquisar: `cloudario.com.br`, `cloudario.app`, `jogocloud.com.br`, `nuvemdiaria.com.br`.

## 2. Crie a VM

| Item | Recomendação |
|---|---|
| Sistema | Ubuntu Server 24.04 LTS |
| Tamanho | O menor disponível basta (1 vCPU / 1 GB). Ex.: AWS `t3.micro` / `t4g.micro`, Azure `B1s`, GCP `e2-micro`. Várias nuvens têm opção de nível gratuito. |
| Região | São Paulo (menor latência para o Brasil) |
| Disco | 10 a 20 GB |
| Acesso | Par de chaves SSH (não use senha) |

**Firewall da nuvem** (Security Group / NSG / regra de firewall da VPC):

| Porta | Origem | Para quê |
|---|---|---|
| 22 (SSH) | **Só o seu IP** | administrar a VM |
| 80 (HTTP) | 0.0.0.0/0 | emissão do certificado e redirecionamento |
| 443 (HTTPS) | 0.0.0.0/0 | o site |

**IP fixo:** reserve um IP público estático e associe à VM (AWS: *Elastic IP*; Azure: IP público *Static*; GCP: *Reserve static address*).
Sem isso o IP muda quando a VM reinicia e o domínio para de funcionar.

## 3. Envie o kit e instale (primeiro só pelo IP)

No seu computador, dentro da pasta onde está o `cloudario`:

```bash
# troque ubuntu@SEU_IP e o caminho da chave
scp -i ~/.ssh/minha-chave.pem -r cloudario ubuntu@SEU_IP:~
ssh -i ~/.ssh/minha-chave.pem ubuntu@SEU_IP

# já dentro da VM
cd cloudario
sudo bash deploy/setup.sh
```

Abra `http://SEU_IP` no navegador. O jogo deve aparecer.
(No Azure o usuário padrão é o que você definiu na criação; no GCP, normalmente o seu usuário do Google.)

## 4. Aponte o DNS para a VM

No painel DNS do seu domínio (no registro.br: *Domínio → DNS → Editar zona*), crie:

| Tipo | Nome | Valor | TTL |
|---|---|---|---|
| A | `@` (ou em branco) | SEU_IP | 300 |
| A | `www` | SEU_IP | 300 |

Espere propagar (de alguns minutos a algumas horas) e confira:

```bash
nslookup seudominio.com.br     # deve responder com SEU_IP
```

> Dica: um TTL baixo (300 s) facilita trocar de servidor depois.

## 5. Ative o HTTPS

Na VM:

```bash
cd ~/cloudario
sudo bash deploy/setup.sh seudominio.com.br voce@email.com
```

O script confere se o DNS já aponta para a VM, emite o certificado e passa a redirecionar HTTP para HTTPS.
A renovação é automática (o certificado vale 90 dias e o certbot renova sozinho).

Pronto: **https://seudominio.com.br** 🎉

## 6. Atualizando o jogo depois

Substitua `site/index.html` pela versão nova e, do seu computador:

```bash
bash cloudario/deploy/update.sh ubuntu@seudominio.com.br ~/.ssh/minha-chave.pem
```

## 7. Checklist de segurança e operação

- [ ] SSH só por chave e só a partir do seu IP
- [ ] Atualizações automáticas de segurança: `sudo apt install unattended-upgrades && sudo dpkg-reconfigure -plow unattended-upgrades`
- [ ] Snapshot do disco da VM depois de tudo configurado
- [ ] Alerta de orçamento na conta da nuvem
- [ ] Monitor de disponibilidade grátis (ex.: UptimeRobot) apontando para `https://seudominio.com.br/health`

## Problemas comuns

| Sintoma | Causa provável |
|---|---|
| Página não abre pelo IP | Porta 80 fechada no firewall da nuvem |
| `setup.sh` diz que o DNS não aponta para a VM | Registro A errado ou ainda propagando; confira com `nslookup` |
| Erro do certbot "Timeout during connect" | Porta 80 bloqueada (o Let's Encrypt valida por ela) |
| Site sem `www` funciona, com `www` não | Falta o registro A de `www` |
| Mudou o IP da VM | Faltou reservar o IP estático (passo 2) |
