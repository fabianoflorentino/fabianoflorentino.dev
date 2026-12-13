---
date: '2026-12-13T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Estar de plantão'
translationKey: sre_chapter_11_being_on_call
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-11.png
translation:
  url: /en/posts/sre-chapter-11-being-on-call/
  text: English version
---

Este é o décimo primeiro post da série sobre o livro [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). O [capítulo 11](https://sre.google/sre-book/being-on-call/) é sobre o **lado humano do pager**: estar de plantão. Se o capítulo 10 ensinou a calibrar o alerta, este trata de quem o atende — e de como organizar o plantão sem queimar a equipe.

## Plantão como engenharia

Estar de plantão não é exclusividade de TI: médicos, engenheiros e pilotos vivem de prontidão. No contexto de operação, porém, o plantão historicamente ficou com times de **Ops** dedicados — gente cujo trabalho era manter o serviço saudável. No Google, essa responsabilidade é dos **SREs**, e a diferença está numa regra simples: no mínimo **50% do tempo de um SRE** é dedicado a engenharia, não a apagar incêndio.

O plantão é necessário, mas é um meio, não um fim. A engenharia é o que impede o plantão de se tornar insustentável.

**Plantão que se sustenta é plantão cercado de engenharia por todos os lados.**

## A vida de um engenheiro de plantão

Quando está de plantão, o engenheiro responde a chamados em **minutos** — em tempos combinados com o time: **5 minutos** para serviços críticos voltados ao usuário, **30 minutos** para sistemas menos sensíveis. O tempo de resposta não é capricho: ele deriva da disponibilidade prometida.

O capítulo dá um exemplo direto: um serviço que precisa de **99,99%** de disponibilidade só pode ficar **~13 minutos fora no trimestre** (veja a [tabela de noves](https://sre.google/sre-book/availability-table/)). Se o SLO é esse, a reação tem que ser da ordem de minutos. Para sistemas com SLO mais folgado, a reação pode ser de dezenas de minutos.

Recebido o chamado, o engenheiro faz **triage** e trabalha na resolução, acionando outras pessoas e escalando quando preciso. Muitos times têm rotação **primária e secundária**: o primário atende os chamados, o secundário cobre o que o primário deixar passar ou os eventos não urgentes.

**O tempo de resposta do plantão é função da disponibilidade que você prometeu — não da pressa do momento.**

## Plantão equilibrado

O ponto mais duro do capítulo é a matemática do equilíbrio. A carga de plantão tem **quantidade** e **qualidade**, e o gestor precisa segurar as duas:

- **Quantidade**: no máximo **25%** do tempo em plantão, até **25%** em outro trabalho operacional e **50%** em engenharia. Essa conta define o tamanho mínimo do time: **oito engenheiros** num time de site único, **seis** num time multi-site.
- **Qualidade**: um incidente custa em média **6 horas** (análise de causa, correção, postmortem). Logo, o teto é **2 incidentes por turno de 12 horas** — e a distribuição ideal de chamados é quase zero na maioria dos dias.

Há também **compensação**: folga ou dinheiro, com teto proporcional ao salário. O teto não é burocracia — é um limite prático de quanto plantão cada pessoa aceita.

**Plantão sem teto vira burnout; com teto, vira sustentável.**

## Sentir-se seguro

Incidente não é hora de improviso. A pesquisa citada no capítulo separa dois modos de pensar: o **intuitivo e automático**, e o **racional e deliberado**. No meio de um outage em sistema complexo, o segundo dá melhores resultados — mas o estresse empurra para o primeiro.

Hormônios de estresse como o **cortisol** favorecem a ação imediata e o abuso de **heurísticas**: se o mesmo chamado tocou quatro vezes na semana e três eram do mesmo sistema externo, é tentador achar que a quarta é igual. É o **viés de confirmação** — e ele leva o engenheiro a perseguir uma hipótese errada desde o início.

A defesa do capítulo é institucional, não individual: **caminhos de escalação claros**, **procedimentos de gestão de incidente bem definidos** e **cultura de postmortem blameless**. Não é coragem que segura o plantonista — é estrutura.

**Sob estresse, o engenheiro confia em estrutura, não em intuição.**

## A carga operacional dos dois extremos

Plantão tem dois riscos opostos. O **overload** acontece quando o trabalho operacional passa do limite — e uma causa clássica é **monitoramento mal calibrado**: chamados demais, duplicados, não acionáveis. A meta é chegar perto da razão **1:1 entre alerta e incidente**. Quando o time não aguenta, existe até a opção radical de **"devolver o pager"** ao time de desenvolvimento até o serviço voltar a ser sustentável.

O **underload** é o risco silencioso: plantão quieto demais, e o engenheiro perde contato com a produção. A defesa é dimensionar o time para que todo mundo fique de plantão **uma ou duas vezes por trimestre** e treinar com exercícios como a **"Roda do Infortúnio"** (_Wheel of Misfortune_) e o evento anual de recuperação de desastres do Google, o **DiRT**.

**Tão perigoso quanto acordar toda hora é nunca ser acordado.**

## O que eu levo deste capítulo

O plantão que eu conheci em catorze anos de operação foi o tradicional: estar de prontidão, atender o que aparecia, sem rotação formal, sem tempo de resposta amarrado a SLO e sem a conta de equilíbrio que o capítulo faz. Funcionava na força de vontade — e a força de vontade tem limite.

O que mais me fez sentido foi a regra dos **50% em engenharia**. Sem saber dar esse nome, foi exatamente o que fiz quando troquei o trabalho manual por **Puppet** e **Ansible**: reduzir o toil para liberar tempo de engenharia. Dias viraram minutos e a fila de chamados caiu **60%** — na prática, eu estava diminuindo a carga operacional do plantão sem chamar assim.

A parte de "sentir-se seguro" também me tocou: eu já vivi o impulso de repetir a última solução que funcionou, em vez de parar e raciocinar. O capítulo me dá a ferramenta que faltava — **estrutura, não intuição** — e me mostra o que eu ainda não tenho: rotação equilibrada, tempos de resposta derivados de SLO e o conceito de devolver o pager. São disciplinas que estudo para aplicar no futuro. Para isso, venho desenvolvendo ferramentas que me ajudam a aplicar o conhecimento e manter claro o conceito — como treinar drills de incidente no estilo da "Roda do Infortúnio" sem esperar o incidente real.

**Eu sabia aguentar o plantão; o capítulo me ensina a dimensioná-lo.**

## Próximos capítulos

No próximo post, vou falar do **Capítulo 12: Troubleshooting eficaz** (_Effective Troubleshooting_). É o capítulo que transforma a investigação de incidente em método.

Acompanhe a série pela página [/series/sre/](/series/sre/).
