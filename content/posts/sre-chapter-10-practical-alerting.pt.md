---
date: '2026-12-08T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Alertas práticos'
translationKey: sre_chapter_10_practical_alerting
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-10.png
translation:
  url: /en/posts/sre-chapter-10-practical-alerting/
  text: English version
---

Este é o décimo post da série sobre o livro [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). Depois de falar de simplicidade, o livro entra na Parte III — as práticas — e o [capítulo 10](https://sre.google/sre-book/practical-alerting/) abre com uma bênção tradicional entre SREs: **que as queries fluam e o pager fique em silêncio** (_may the queries flow, and the pager stay silent_).

## O pager silencioso é o objetivo

A frase é mais do que um voto: é uma meta de engenharia. Um sistema de alerta que funciona bem quase não toca — só chama alguém quando existe algo real, novo e que exige ação. Pager tocando toda hora não é operação, é ruído, e ruído deixa de ser ouvido muito rápido.

O capítulo conecta alerta ao que já vimos em monitoramento. Monitorar é a base da [Hierarquia de Necessidades de Produção](https://sre.google/sre-book/monitoring-distributed-systems/); alertar é a ponta dela — a decisão de acordar um humano. E essa decisão, mal calibrada, custa caro.

**Pager em silêncio não é alerta quebrado; é alerta que só dispara quando precisa.**

## Alertar no serviço, não na máquina

Num sistema grande, ser alertado por falha de máquina individual é inaceitável: dado assim é barulhento demais para gerar ação. Por isso os sistemas do Google foram desenhados para **agregar sinais e podar outliers** — em vez de vigiar peça por peça, monitora-se o serviço.

O capítulo conta essa história pela evolução do **Borgmon**, o sistema de monitoramento e alerta que nasceu ao lado do [Borg](https://sre.google/sre-book/production-environment/), o escalonador de tarefas do Google. Em vez de scripts de checagem, ele coleta **séries temporais** — métricas rotuladas ao longo do tempo — e avalia regras sobre elas. O ponto central: dá para alertar sobre o **objetivo de alto nível do serviço** e, ainda assim, manter a granularidade para inspecionar um componente específico quando precisar.

**Agregar para decidir, descer ao detalhe para investigar.**

## Três saídas, três destinos

O capítulo separa o que sai do monitoramento em três trilhos:

- **Page**: o alerta que acorda a rotação de on-call. Só para o que é urgente e acionável.
- **Ticket**: o que importa, mas pode esperar — cai numa fila.
- **Log**: todo o resto, guardado para análise futura.

A separação parece burocrática, mas é o que impede o pager de virar lixeira. Sem ela, tudo vira page — e aí nenhum page vale nada.

**Se tudo é urgente, nada é.**

## Deixar o alerta amadurecer

Alerta "flapa": alterna de estado rápido demais. Um pico de um minuto derruba uma regra, ela volta, derruba de novo — e o humano recebe uma rajada de mensagens sobre algo que já passou.

A defesa é simples e aparece na própria sintaxe das regras: exigir uma **duração mínima**. Um alerta só dispara se a condição se sustentar por um período — tipicamente pelo menos dois ciclos de avaliação. No exemplo do capítulo, a regra espera a taxa de erros passar de **1% por dois minutos** antes de acordar alguém.

Há um segundo filtro no mesmo exemplo: além da proporção de erros, a regra exige um **volume mínimo** de erros. É a diferença entre "está piorando" e "está piorando de um jeito que importa".

**Alerta bom tem duração mínima e um limiar que filtra o transitório.**

## Quem recebe o quê

Disparar o alerta é só metade do caminho. O **Alertmanager** — o serviço central que recebe os disparos do Borgmon — faz o roteamento: **inibir** um alerta quando outro mais importante já está ativo, **deduplicar** o mesmo problema vindo de fontes diferentes e **espalhar ou agrupar** notificações conforme os rótulos.

Tudo isso responde à pergunta que atravessa o capítulo: cada notificação deve ir para o destino certo — page para o on-call, ticket para a fila, e o resto para um dashboard, sem incomodar ninguém.

E esse modelo não ficou preso ao Google: o [**Prometheus**](https://prometheus.io) nasceu como o herdeiro open source do Borgmon, com a mesma ideia de série temporal como fonte de alerta.

**Alerta sem roteamento vira tempestade; com roteamento, vira contrato.**

## O que eu levo deste capítulo

Em um cliente de grande porte, montei um dashboard de **Zabbix + Grafana** em containers para dar uma visão "ao vivo" do ambiente. O objetivo era exatamente a metade proativa dessa bênção: agir antes de o problema virar alerta ou ticket. E funcionou — num banco **Oracle**, o problema foi identificado no painel antes mesmo de gerar alerta e abertura de change.

Isso é o pager em silêncio conquistado na marra: quanto mais a gente enxerga cedo e corrige na origem, menos a notificação precisa disparar. O capítulo me dá nome e estrutura para algo que eu fazia por intuição.

Mas a outra metade — o alerta em si — eu sempre tratei de forma mais simples. Meus alertas eram de **limiar sobre recurso** (CPU, memória, disco), mais perto de "causa" do que de "sintoma". Não havia agregação por serviço, duração mínima deliberada nem roteamento formal entre page e ticket. A engenharia de alerta que o capítulo descreve é, para mim, caminho em construção — e é por isso que venho desenvolvendo ferramentas para praticar a calibração de limiares e manter claro o conceito, sem incomodar ninguém de verdade.

**Eu já sabia agir antes do alerta; o capítulo me ensina a fazer o alerta valer a pena quando ele precisa existir.**

## Próximos capítulos

No próximo post, vou falar do **Capítulo 11: Estar de plantão** (_Being On-Call_). É o capítulo sobre o lado humano do pager — como organizar o on-call sem queimar a equipe.

Acompanhe a série pela página [/series/sre/](/series/sre/).
