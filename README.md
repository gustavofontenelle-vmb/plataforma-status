# Aviso do CRM

Este repositório publica o **aviso de instabilidade** do CRM da VMB e da Plataforma dos corretores.
Ele fica no GitHub, **fora do Supabase e da Cloudflare**, então continua no ar quando o sistema cai.

São duas saídas, publicadas pelo GitHub Pages:

| O quê | Endereço |
|---|---|
| Arquivo que o **CRM da VMB** lê (banner no topo) | https://gustavofontenelle-vmb.github.io/plataforma-status/vmb.json |
| Arquivo que a **Plataforma** lê | https://gustavofontenelle-vmb.github.io/plataforma-status/plataforma.json |
| **Página de status** da VMB, para as pessoas | https://gustavofontenelle-vmb.github.io/plataforma-status/ |
| Página de status da Plataforma | https://gustavofontenelle-vmb.github.io/plataforma-status/?onde=plataforma |

> ⚠️ **O repositório é público.** O aviso nunca leva nome de cliente, número de proposta, telefone
> ou detalhe interno. Só texto genérico ("Instabilidade no sistema, estamos resolvendo").

---

## Como publicar ou remover um aviso

1. Abra **Actions → Aviso do CRM → Run workflow** (no computador ou no app **GitHub Mobile**:
   repositório → Actions → Aviso do CRM → Run workflow).
2. Preencha:
   - **O que fazer:** `publicar` ou `remover`.
   - **Em qual sistema:** `vmb`, `plataforma` ou `as-duas`.
   - **Tipo:** `instabilidade`, `manutencao`, `resolvido` ou `informativo` (só vale para publicar).
   - **Título:** opcional, até 120 letras. Vazio, entra um título padrão do tipo.
   - **Mensagem:** obrigatória para publicar, até 600 letras.
   - **Horas:** depois de quantas horas o aviso some sozinho. `0` = só some quando alguém remover.
3. Clique em **Run workflow**. Em geral o aviso aparece em 1 a 2 minutos. O CRM confere a cada
   minuto; a página de status também.

Cada publicação vira um commit em `site/`, então o histórico mostra quem publicou o quê e quando.
A faixa **não tem botão de fechar**: ela fica para todo mundo até alguém rodar o `remover` ou até passar o prazo em horas. Publicar um aviso novo **substitui** o anterior.

### Mensagens prontas

Copie, ajuste o horário e publique. Assim ninguém escreve aviso do zero no meio da crise.

| Momento | Tipo | Título | Mensagem |
|---|---|---|---|
| Algo caiu, investigando | `instabilidade` | Instabilidade no sistema | Algumas telas podem não carregar ou não salvar. A equipe já está verificando. Se algo não salvou, espere o próximo aviso antes de tentar de novo. |
| Causa identificada | `instabilidade` | Instabilidade no sistema | Já sabemos a causa e estamos corrigindo. Evite registrar informações importantes até o próximo aviso. |
| Voltou ao normal | `resolvido` | O sistema voltou ao normal | O sistema voltou a funcionar às 15h. Se você salvou algo entre 14h e 15h, confira se apareceu. Se não apareceu, registre de novo. |
| Manutenção marcada | `manutencao` | Manutenção programada | Hoje, das 22h às 23h, o sistema pode ficar fora do ar para manutenção. |

Sugestão de prazo: `resolvido` com **6 horas**; `instabilidade` com **12** (e remover ou publicar o
`resolvido` assim que voltar); `manutencao` até o fim dela.

---

## Como montar este repositório (uma vez só)

1. No GitHub, na conta **gustavofontenelle-vmb**, crie um repositório **público** chamado
   **`plataforma-status`**, sem README.
2. Envie os arquivos desta pasta mantendo as pastas: `.github/workflows/aviso.yml`,
   `scripts/gravar-aviso.sh`, `site/index.html`, `site/vmb.json`, `site/plataforma.json` e este
   `README.md`. (Pelo site: **Add file → Upload files** e arraste a pasta inteira. A pasta
   `.github` começa com ponto e pode ficar oculta no Windows: confira que ela foi junto.)
3. **Settings → Pages → Build and deployment → Source: GitHub Actions.**
4. **Settings → Actions → General → Workflow permissions:** deixe em "Read and write permissions".
5. Rode o workflow uma vez com **remover · as-duas**. Isso publica a página pela primeira vez.
6. Abra os endereços da tabela lá em cima e confira: a página diz "funcionando normalmente" e o
   `vmb.json` mostra `"ativo": false`.
7. **Settings → Collaborators:** dê acesso de escrita (Write) a quem pode publicar avisos. Tenha
   pelo menos duas ou três pessoas, para nunca depender de uma só.

## Testar sem o GitHub

```bash
ACAO=publicar ONDE=vmb TIPO=instabilidade MENSAGEM="teste" HORAS=1 bash scripts/gravar-aviso.sh
cat site/vmb.json
```

## Quando o GitHub também cair

É raro o GitHub cair junto com o Supabase ou a Cloudflare, mas acontece. Nesse caso o aviso vai
pelo **grupo de WhatsApp "Avisos do CRM"**, com as mesmas mensagens prontas.

## O formato do arquivo

O CRM lê este formato em `src/app/avisoDoSistema.ts`. Mudou um, mude o outro.

```json
{
  "ativo": true,
  "id": "20261203T143000Z-123456789",
  "tipo": "instabilidade",
  "titulo": "Instabilidade no sistema",
  "mensagem": "Algumas telas podem não carregar…",
  "publicado_em": "2026-12-03T14:30:00Z",
  "expira_em": "2026-12-04T02:30:00Z"
}
```

Aviso com `"ativo": false`, vencido (`expira_em` no passado), com tipo desconhecido ou sem
mensagem **não aparece**: o CRM e a página tratam como "funcionando normalmente".
