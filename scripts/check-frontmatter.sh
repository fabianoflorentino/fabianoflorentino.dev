#!/usr/bin/env sh
#
# check-frontmatter.sh - Valida translationKey em posts traduzidos.
#
# Uso: sh scripts/check-frontmatter.sh [content_dir]
#   content_dir: diretório de conteúdo (default: content)
#
# Regras:
# - Par (mesma base em dois ou mais idiomas): TODOS devem ter translationKey
#   com o MESMO valor (senão o Hugo não emparelha as traduções).
# - Post sem par (apenas um idioma): aviso se translationKey ausente
#   (recomendado para permitir tradução futura).
#
# Exit code: 0 se tudo OK, 1 se houver erro (par sem translationKey ou divergente).

set -u

CONTENT_DIR="${1:-content}"
if [ ! -d "${CONTENT_DIR}" ]; then
  echo "❌ Diretório '${CONTENT_DIR}' não existe." >&2
  exit 1
fi

ERRORS=0
WARNINGS=0

# get_key <arquivo> -> valor de translationKey no frontmatter (ou vazio).
# Lê apenas o bloco YAML delimitado por --- no início do arquivo.
get_key() {
  file="$1"
  sed -n '1,/^---$/p' "$file" \
    | sed -n '2,/^---$/p' \
    | grep '^translationKey:' \
    | head -n 1 \
    | sed -E "s/^translationKey:[[:space:]]*//; s/^['\"]//; s/['\"]$//"
}

BASES="$(find "${CONTENT_DIR}" \( -name '*.pt.md' -o -name '*.en.md' -o -name '*.es.md' \) -type f 2>/dev/null | sed -E 's/\.(pt|en|es)\.md$//' | sort -u)"

if [ -z "$BASES" ]; then
  echo "⚠️  Nenhum post .pt.md/.en.md/.es.md encontrado em '${CONTENT_DIR}'."
  exit 0
fi

for base in $BASES; do
  rel="${base#${CONTENT_DIR}/}"
  files=""
  count=0
  for lang in pt en es; do
    f="${base}.${lang}.md"
    if [ -f "$f" ]; then
      files="${files}${f} "
      count=$((count + 1))
    fi
  done

  if [ "$count" -ge 2 ]; then
    keys=""
    mismatch=0
    empty=0
    for f in $files; do
      key="$(get_key "$f")"
      if [ -z "$key" ]; then
        empty=1
      fi
      if [ -n "$keys" ] && [ "$keys" != "$key" ]; then
        mismatch=1
      fi
      keys="$key"
    done

    if [ "$empty" -eq 1 ]; then
      echo "  ❌ ${rel}: par sem translationKey em algum idioma"
      ERRORS=$((ERRORS + 1))
    elif [ "$mismatch" -eq 1 ]; then
      echo "  ❌ ${rel}: translationKey divergente entre os idiomas"
      ERRORS=$((ERRORS + 1))
    fi
  else
    file="$(echo "$files" | tr ' ' '\n' | sed '/^$/d' | head -n 1)"
    key="$(get_key "$file")"
    if [ -z "$key" ]; then
      echo "  ⚠️  ${rel}: apenas um idioma e sem translationKey"
      WARNINGS=$((WARNINGS + 1))
    fi
  fi
done

echo ""
echo "📄 Resumo: $(printf '%s\n' "$BASES" | wc -l | tr -d ' ') base(s), ${ERRORS} erro(s), ${WARNINGS} aviso(s)"

if [ "${ERRORS}" -gt 0 ]; then
  echo "❌ Frontmatter com problemas: adicione/alinhe translationKey nos pares." >&2
  exit 1
fi

echo "✅ Frontmatter OK."
exit 0
