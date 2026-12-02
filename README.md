# ☁️ Cloudário

Jogos diários de **cloud computing**, no estilo Termo, Connections e Futbol-11: um desafio novo por dia, igual para todo mundo, para aprender arquitetura em nuvem jogando 5 minutos por dia.

## Jogos

| Jogo | Como funciona |
|---|---|
| **Monte a Arquitetura** | Complete o diagrama de um sistema real (24 cenários) arrastando ou tocando na peça certa. No fim, a explicação e os serviços equivalentes em AWS, Azure e Google Cloud. |
| **Quiz de Arquitetura** | 10 decisões de arquitetura por dia em 3 níveis (210 perguntas), organizadas pelos domínios das certificações de arquiteto. |
| **Cruzadinha Cloud** | Palavras cruzadas mini geradas automaticamente a cada dia. |
| **Cloud Grid** | Grade 3x3: provedor na linha, categoria na coluna. |
| **Cloud Bingo** | Um serviço por vez: encaixe na cartela 4x4 pela categoria ou pelo provedor. |
| **Cloudle** | Adivinhe o termo de cloud do dia em 6 tentativas. |
| **Cloud Connections** | 16 termos, 4 grupos escondidos. |

Também tem **sequência de dias (streak)**, placar compartilhável em emoji e arquivo de dias anteriores.

## Como funciona por dentro

- **Um único arquivo:** `site/index.html` (HTML + CSS + JavaScript puro, sem build e sem dependências).
- **Desafio diário determinístico:** cada puzzle é gerado a partir de uma semente baseada na data (fuso de São Paulo), então todos jogam o mesmo desafio sem precisar de backend.
- **Progresso local:** tudo fica no `localStorage` do navegador.

## Rodar localmente

Abra `site/index.html` no navegador, ou sirva a pasta:

```bash
python3 -m http.server -d site 8080
# http://localhost:8080
```

## Deploy

O passo a passo completo (VM Ubuntu + nginx + domínio + HTTPS grátis) está em [`docs/DEPLOY.md`](docs/DEPLOY.md).

### Deploy automático (GitHub Actions)

A cada push na `main` que altere `site/`, o workflow [`deploy.yml`](.github/workflows/deploy.yml) envia o site para a VM. Configure em **Settings → Secrets and variables → Actions**:

| Tipo | Nome | Valor |
|---|---|---|
| Secret | `VM_HOST` | IP ou domínio da VM |
| Secret | `VM_USER` | usuário SSH (ex.: `ubuntu`) |
| Secret | `VM_SSH_KEY` | chave privada SSH com acesso à VM |
| Variable | `SITE_URL` | `https://seudominio.com.br` (opcional, para checar o site após o deploy) |

Sem os segredos, o workflow roda e apenas ignora o deploy.

> A porta 22 da VM precisa aceitar conexões dos runners do GitHub. Se você restringiu o SSH ao seu IP, use um usuário só para deploy, com permissão apenas de atualizar o site.

## Estrutura

```
site/index.html                o jogo
deploy/setup.sh                instala nginx, publica o site e emite o HTTPS na VM
deploy/update.sh               atualiza o site a partir do seu computador
deploy/nginx-cloudario.conf    configuração do nginx
docs/DEPLOY.md                 guia de deploy
.github/workflows/deploy.yml   deploy automático
```

## Próximos passos

- Backend para ranking global, estatísticas do dia e sequência salva por conta
- Imagem de pré-visualização para compartilhamento (Open Graph)
- Ampliar os bancos de perguntas e de arquiteturas
