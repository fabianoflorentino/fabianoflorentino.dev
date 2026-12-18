# Adicionar Espanhol (es) ao site

Plano para tornar o site trilíngue (pt + en + es). O custo dominante é a
**tradução de conteúdo**, não a infraestrutura — o Hugo já é multilíngue por
design. O ponto de atenção é o seletor de idioma, hoje hardcoded para PT/EN.

## 1. Configuração — `hugo.yaml`

- [ ] Adicionar bloco `es:` em `languages:` (abaixo de `en:`), com:
  - `languageName: "Español"`, `languageCode: "es"`, `weight: 3`.
  - `menus.main` (mesma estrutura do `pt`/`en`).
  - `params:` completo — traduzir ~460 linhas: `about`, `hero`, `experience`,
    `education`, `projects`, `contact`. O bloco pt vive no `params:` top-level;
    `languages.es.params` passa a ser o override em espanhol (idem ao `en`).
- [ ] Avaliar `defaultContentLanguageInSubdir` (hoje `false`): manter `false`
  para o pt continuar na raiz; `es` e `en` ficam em `/es/` e `/en/`
  automaticamente.

## 2. i18n

- [ ] Criar `i18n/es.yaml` com os 10 strings (`hello`, `blog`, `about`,
  `contact`, `home`, `project_eyebrow`, `project_demo`, `project_code`,
  `back_to_top`, `filter_by_tag`).

## 3. Posts

- [ ] Criar `content/posts/<slug>.es.md` para os **24 posts** (tradução).

## 4. Currículo

- [ ] Criar `content/resume.es.md`.

## 5. Seletor de idioma (o passo "escondido")

- [ ] Refatorar `layouts/partials/sections/header.html:208-226` — hoje é um
  toggle de 2 posições hardcoded (`PT`/`EN`, classe `is-en`, JS com
  `classList.toggle("is-en")`). Substituir por um seletor genérico (dropdown ou
  3 rótulos) iterando sobre `.AllTranslations`.
- [ ] Ajustar o JS (linhas 250-264) e o CSS da `.lang-switch` (em `assets/`).

## 6. SEO / cabeçalho

- [ ] Confirmar geração de `hreflang` para 3 idiomas em
  `layouts/_default/baseof.html` / `head`.

## 7. Tooling que assume apenas pt/en

- [ ] `Makefile`: `new-post-pt` e `new-post-en` → adicionar `new-post-es`.
- [ ] `scripts/rename-post.sh`: `for lang in pt en` → `pt en es` (linhas 62, 79).
- [ ] `scripts/check-frontmatter.sh`: incluir `*.es.md` no `find` e na checagem
  de par (linhas 38, 46-51).
- [ ] `scripts/check-slugs.sh`: incluir `*.es.md` no `find` e nos pares
  (linhas 51, 63, 67-71).

## Ordem sugerida

1. Tooling + skills (suporte ao trio) → 2. `hugo.yaml` + i18n + seletor de
   idioma → 3. Traduzir `params` → 4. Traduzir posts e currículo.
