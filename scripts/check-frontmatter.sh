#!/usr/bin/env sh
#
# check-frontmatter.sh - Valida paridade de frontmatter em posts traduzidos.
#
# Uso: sh scripts/check-frontmatter.sh [content_dir]
#   content_dir: diretório de conteúdo (default: content)
#
# Regras:
# - Par (mesma base em dois ou mais idiomas): os campos `series`, `date`,
#   `image` e `draft` devem ter o MESMO valor em todos os idiomas, para que o
#   post publique e seja apresentado de forma consistente.
# - As traduções são vinculadas automaticamente pelo slug compartilhado
#   (mesma base .pt.md/.en.md/.es.md); não há `translationKey` para validar.
#
# Exit code: 0 se tudo OK, 1 se houver erro (campo divergente).

set -u

CONTENT_DIR="${1:-content}"
if [ ! -d "${CONTENT_DIR}" ]; then
  echo "❌ Diretório '${CONTENT_DIR}' não existe." >&2
  exit 1
fi

ERRORS=0
FIELDS="series date image draft"

# get_field <arquivo> <campo> -> valor do campo no frontmatter (ou vazio).
# Lê apenas o bloco YAML delimitado por --- no início do arquivo.
get_field() {
  file="$1"
  field="$2"
  sed -n '2,/^---$/p' "$file" \
    | grep "^${field}:" \
    | head -n 1 \
    | sed -E "s/^${field}:[[:space:]]*//; s/^['\"]//; s/['\"]$//"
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
  [ "$count" -lt 2 ] && continue

  for field in $FIELDS; do
    ref=""
    mismatch=0
    for f in $files; do
      val="$(get_field "$f" "$field")"
      if [ -n "$ref" ] && [ "$ref" != "$val" ]; then
        mismatch=1
      fi
      ref="$val"
    done
    if [ "$mismatch" -eq 1 ]; then
      echo "  ❌ ${rel}: campo '${field}' divergente entre os idiomas"
      ERRORS=$((ERRORS + 1))
    fi
  done
done

echo ""
echo "📄 Resumo: $(printf '%s\n' "$BASES" | wc -l | tr -d ' ') base(s), ${ERRORS} erro(s)"

if [ "${ERRORS}" -gt 0 ]; then
  echo "❌ Frontmatter com divergências entre idiomas." >&2
  exit 1
fi

echo "✅ Frontmatter OK."
exit 0
