---
date: '2026-12-21T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Resposta a emergências'
translationKey: sre_chapter_13_emergency_response
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-13.png
---

Este é o décimo terceiro post da série sobre o livro [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). O [capítulo 13](https://sre.google/sre-book/emergency-response/) é sobre o que fazer quando o sistema quebra de verdade — e por que a resposta, mais do que o problema, define a saúde de uma operação.

## Não entre em pânico

Emergência é o momento em que o sistema sai do trilho e alguém precisa agir agora. O capítulo abre com a instrução mais simples e mais difícil de cumprir: **não entre em pânico**. Ninguém está em perigo físico — só alguns elétrons estão em apuros. Respire e siga o processo.

Se a pressão apertar, **chame mais gente**. Em último caso, pagina-se a empresa inteira. Ninguém nasce respondendo bem a uma emergência: a resposta decente vem de **preparação e treino** — periódicos, pertinentes e práticos, com apoio da gestão para gastar tempo, energia e até disponibilidade nisso.

**Emergência se responde com processo, não com reflexo.**

## Os três gatilhos

O capítulo conta três incidentes reais, cada um com uma origem diferente:

- **Emergência induzida por teste**: um teste bloqueou o acesso a um banco de dados MySQL — um entre uma centena — e expôs dependências ocultas que derrubaram serviços internos e externos em minutos.
- **Emergência induzida por mudança**: uma alteração de configuração empurrada globalmente numa sexta-feira causou **crash-loop** em praticamente toda a frota, derrubando sistemas internos e externos ao mesmo tempo.
- **Emergência induzida por processo**: um bug na automação de descomissionamento mandou máquinas do mundo inteiro para a fila de **Diskerase** — a fila que apaga os discos.

Três origens diferentes, mas o capítulo não se prende ao gatilho. O que ele analisa é a **resposta**.

**O gatilho muda; a disciplina da resposta, não.**

## A pessoa com mais contexto

Nos três casos, a resolução não veio de um herói solitário. Veio de **jogar a rede mais longe**: envolver mais gente, buscar ajuda, fazer o que for preciso — e rápido.

O capítulo aponta um detalhe contraintuitivo: a pessoa com mais estado sobre o incidente costuma ser **a que disparou o gatilho**. No caso da mudança global, foi o próprio engenheiro do push que, acompanhando os canais em tempo real, fez o rollback em cinco minutos. Foi sorte — ele não precisava estar ali —, mas a lição fica: **use quem tem mais contexto, mesmo que tenha sido quem apertou o botão**.

**Na emergência, o melhor recurso é quem tem mais contexto — não o herói mais rápido.**

## Rollback e monitoramento fazem parte da resposta

A emergência induzida por teste ensinou uma lição cara: os **procedimentos de rollback não tinham sido testados** em ambiente de teste e, por isso, falharam, alongando o outage. O teste em si funcionou — revelou dependências ocultas —, mas a volta atrás não estava ensaiada.

O outro caso mostrou o **monitoramento dos dois lados**: ele detectou o problema em segundos, mas também disparou alertas em massa, inundando os plantonistas e atrapalhando a própria comunicação. Monitoramento bom não é o que grita mais — é o que **aponta com precisão**.

**Testar o rollback é tão importante quanto testar a mudança.**

## Aprenda do passado, teste o futuro

Depois de mitigar, o capítulo insiste: **documente**. Manter o histórico de outages — postmortems publicados e organizados — é o que impede o mesmo outage de acontecer de novo, com quase os mesmos gatilhos.

E há as perguntas grandes: o que acontece se a energia cair? Se o datacenter principal apagar? Se alguém comprometer o servidor web? Quem você chama? Quem assina o cheque? A resposta do capítulo é **teste proativo**: prefira quebrar o sistema às duas da tarde, com o time inteiro por perto, a quebrar às duas da manhã de sábado.

**Melhor quebrar de propósito do que ser pego de surpresa.**

## O que eu levo deste capítulo

Em catorze anos de operação, respondi a emergências do jeito que a maioria responde: **reativo, na força do conhecimento individual**. Nunca houve um processo formal de resposta, papéis definidos ou um histórico estruturado do que quebrou e por quê. O capítulo me mostra o que eu não tinha — e confirma algo que eu sentia na pele.

O paralelo mais honesto é o do "jogar a rede mais longe". Na plataforma de saúde que ajudei a estabilizar, a investigação só andou quando reunimos **operação, rede, banco, aplicação e contas** — gente que carregava um pedaço do contexto. A solução não estava num único cérebro, e isso é exatamente o que o capítulo ensina.

O que eu ainda não tenho é o resto: rollback ensaiado, histórico de outages publicado e o hábito de quebrar o sistema de propósito antes que ele quebre sozinho. É a disciplina que estudo para aplicar no futuro — e, para isso, venho desenvolvendo ferramentas para treinar resposta a emergência em ambiente controlado, sem esperar o incidente real para aprender.

**Eu sabia apagar o incêndio; o capítulo me ensina a treinar antes de ele começar.**

## Próximos capítulos

No próximo post, vou falar do **Capítulo 14: Gestão de incidentes** (_Managing Incidents_). É onde a resposta ganha comando, papéis e uma linha clara de autoridade.

Acompanhe a série pela página [/series/sre/](/series/sre/).
