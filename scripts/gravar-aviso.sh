#!/usr/bin/env bash
# Grava o aviso do CRM em site/vmb.json e/ou site/plataforma.json.
#
# Quem chama é o workflow "Aviso do CRM" (.github/workflows/aviso.yml), com os campos que a
# pessoa preencheu em "Run workflow". Os campos chegam por VARIÁVEL DE AMBIENTE e entram no
# JSON pelo jq, nunca colados no script: assim um texto com aspas, crases ou "$(...)" vira só
# texto, e não quebra o arquivo nem roda nada.
#
# O formato do arquivo é o que o CRM lê (src/app/avisoDoSistema.ts, no repositório do CRM).
# Mudou um, mude o outro.
#
#   publicar → {"ativo": true, "id", "tipo", "titulo", "mensagem", "publicado_em", "expira_em"}
#   remover  → {"ativo": false, "atualizado_em"}
#
# Para testar na sua máquina:
#   ACAO=publicar ONDE=vmb TIPO=instabilidade MENSAGEM="teste" HORAS=1 bash scripts/gravar-aviso.sh
set -euo pipefail

ACAO="${ACAO:-}"
ONDE="${ONDE:-}"
TIPO="${TIPO:-}"
TITULO="${TITULO:-}"
MENSAGEM="${MENSAGEM:-}"
HORAS="${HORAS:-12}"
PASTA="${PASTA:-site}"
RODADA="${GITHUB_RUN_ID:-local}"

recusar() {
  echo "::error::$1" >&2
  echo "RECUSADO: $1" >&2
  exit 1
}

# Tira espaços e quebras de linha das pontas (o campo do GitHub às vezes vem com elas).
aparar() { jq -rn --arg t "$1" '$t | gsub("^\\s+|\\s+$"; "")'; }
# Conta letras como o CRM conta (caracteres, não bytes: "ç" é uma letra só).
letras() { jq -rn --arg t "$1" '$t | length'; }

case "$ACAO" in publicar | remover) ;; *) recusar "Ação '$ACAO' não existe: use publicar ou remover." ;; esac

case "$ONDE" in
  vmb) ARQUIVOS=("vmb.json") ;;
  plataforma) ARQUIVOS=("plataforma.json") ;;
  as-duas) ARQUIVOS=("vmb.json" "plataforma.json") ;;
  *) recusar "Onde '$ONDE' não existe: use vmb, plataforma ou as-duas." ;;
esac

AGORA_S="$(date -u +%s)"
AGORA="$(date -u -d "@$AGORA_S" +%Y-%m-%dT%H:%M:%SZ)"
mkdir -p "$PASTA"

if [ "$ACAO" = "remover" ]; then
  for arquivo in "${ARQUIVOS[@]}"; do
    jq -n --arg agora "$AGORA" '{ativo: false, atualizado_em: $agora}' >"$PASTA/$arquivo"
    echo "Aviso removido de $arquivo"
  done
  exit 0
fi

case "$TIPO" in
  instabilidade | manutencao | resolvido | informativo) ;;
  *) recusar "Tipo '$TIPO' não existe: use instabilidade, manutencao, resolvido ou informativo." ;;
esac

TITULO="$(aparar "$TITULO")"
MENSAGEM="$(aparar "$MENSAGEM")"

[ -n "$MENSAGEM" ] || recusar "Para publicar, escreva a mensagem."
[ "$(letras "$MENSAGEM")" -le 600 ] || recusar "A mensagem tem $(letras "$MENSAGEM") letras; o máximo é 600."
[ "$(letras "$TITULO")" -le 120 ] || recusar "O título tem $(letras "$TITULO") letras; o máximo é 120."
[[ "$HORAS" =~ ^[0-9]+$ ]] || recusar "Horas '$HORAS' não é um número inteiro (use 0 para não sumir sozinho)."
[ "$HORAS" -le 720 ] || recusar "Horas $HORAS passa de 30 dias (720). Use 0 para não sumir sozinho."

if [ "$HORAS" -eq 0 ]; then
  EXPIRA=""
else
  EXPIRA="$(date -u -d "@$((AGORA_S + HORAS * 3600))" +%Y-%m-%dT%H:%M:%SZ)"
fi

# O id muda a cada publicação: é ele que faz o aviso reaparecer para quem já tinha clicado em
# "Entendi" no anterior.
ID="$(date -u -d "@$AGORA_S" +%Y%m%dT%H%M%SZ)-$RODADA"

for arquivo in "${ARQUIVOS[@]}"; do
  jq -n \
    --arg id "$ID" \
    --arg tipo "$TIPO" \
    --arg titulo "$TITULO" \
    --arg mensagem "$MENSAGEM" \
    --arg agora "$AGORA" \
    --arg expira "$EXPIRA" \
    '{
      ativo: true,
      id: $id,
      tipo: $tipo,
      titulo: $titulo,
      mensagem: $mensagem,
      publicado_em: $agora,
      expira_em: (if $expira == "" then null else $expira end)
    }' >"$PASTA/$arquivo"
  echo "Aviso publicado em $arquivo (tipo $TIPO, some em: ${EXPIRA:-só ao remover})"
done
