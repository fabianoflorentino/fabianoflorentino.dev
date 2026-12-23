---
date: '2026-12-22T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Gestão de incidentes'
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-14.png
---

Este é o décimo quarto post da série sobre o livro [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). O [capítulo 14](https://sre.google/sre-book/managing-incidents/) é sobre como gerenciar um incidente — e por que a estrutura de comando, mais do que o talento técnico, define se a resposta vai conter ou ampliar o estrago.

## O incidente desgovernado

O capítulo abre com Mary, plantonista às 2 da tarde de uma quinta-feira. O pager dispara: um datacenter parou de servir tráfego. Minutos depois cai o segundo — e logo o terceiro de cinco. O rollback não resolve; a engenheira que escreveu o código é acordada às 3h30; colegas começam a "só olhar"; executivos cobram ETA e sugerem coisas como "aumente o tamanho da página". No meio do caos, alguém faz uma alteração por conta própria que derruba o que restava.

Ninguém ali estava de má-fé — todos faziam o que achavam ser seu trabalho. O que faltou foi **estrutura**, e o capítulo aponta três perigos:

- **Foco técnico agudo**: a plantonista estava tão mergulhada na correção que perdeu a visão do todo.
- **Má comunicação**: ninguém sabia o que o colega estava fazendo.
- ***Freelancing***: alterações feitas em paralelo, sem coordenação, que pioram o incidente.

**Incidente desgovernado não é falta de competência — é falta de estrutura.**

## Papéis que dão autonomia

A gestão de incidentes do Google se baseia no **Incident Command System (ICS)**, um modelo de comando de emergências conhecido pela clareza e escalabilidade. O princípio central é a **separação recursiva de responsabilidades** em papéis distintos:

- **Comando**: o *incident commander* guarda o estado de alto nível e estrutura a força-tarefa, delegando conforme a prioridade.
- **Operação**: o *Ops lead* aplica as ferramentas operacionais — e é o único grupo autorizado a mexer no sistema durante o incidente.
- **Comunicação**: a face pública, responsável por atualizar o time e as partes interessadas.
- **Planejamento**: cuida do que é de longo prazo — abrir bugs, organizar handoffs, rastrear o que divergiu do normal.

O contraintuitivo é que separar papéis **dá mais autonomia**, não menos. Cada um age dentro do seu escopo sem precisar adivinhar o que o outro está fazendo.

**Papel claro é o que liberta — não o que engessa.**

## Posto de comando e documento vivo

Interessados precisam saber **onde** interagir com o comandante. Muitas vezes isso vira uma *war room* física; outras vezes cada um fica na própria mesa, acompanhando um canal central — no Google, o **IRC**, que ainda funciona como registro da comunicação do incidente.

A responsabilidade mais importante do comandante é manter um **documento vivo de estado do incidente**, editável por várias pessoas ao mesmo tempo. Pode ser bagunçado, mas precisa ser funcional — e a informação mais importante fica no topo. Esse documento é guardado para o postmortem.

E o comando precisa de **handoff claro**: na troca de turno, o novo comandante só assume depois de um reconhecimento explícito — "você é o comandante agora, ok?".

**O comando precisa ser visível, e o estado precisa estar escrito.**

## Quando declarar um incidente

Melhor declarar cedo e fechar simples do que montar a estrutura horas depois de o problema ter crescido. O capítulo dá três perguntas para decidir:

- Você precisa envolver um segundo time?
- O outage é visível para o cliente?
- O problema continua sem solução após uma hora de análise concentrada?

Se qualquer uma for verdade, é um incidente. E a proficiência **atrofia** quando não é usada — por isso o framework deve ser exercitado em mudanças do dia a dia e em testes de disaster recovery.

**Declarar cedo e fechar simples é melhor que declarar tarde e correr.**

## O músculo do comando

O capítulo fecha com práticas curtas: **priorize** (estanque o sangramento, restaure o serviço, preserve as evidências), **prepare** (documente o processo antes), **confie** (autonomia total dentro do papel), **observe a si mesmo** (se o pânico bater, peça reforço), **reconsidere** (avalie se ainda faz sentido seguir o caminho) e **pratique** (use o processo até virar hábito).

E a última: **mude de papel**. Foi comandante da última vez? Desta vez seja operação ou comunicação. Todo mundo precisa conhecer cada função.

**Comando de incidente é músculo — sem treino, atrofia.**

## O que eu levo deste capítulo

Em catorze anos de operação, respondi a incidentes e cuidei de fila de chamados — mas nunca montei uma estrutura de comando. Numa consultoria de monitoramento, reduzi a fila em mais de 60% e zerei o backlog de entregas. Isso era **gestão de fila, não gestão de incidente**: não havia comandante, papéis separados, documento vivo nem handoff explícito. Na crise, era todo mundo "só olhando" o mesmo terminal — o retrato exato do incidente desgovernado que abre o capítulo.

O que mais reconheci foi o *freelancing*: a alteração feita em paralelo, com a melhor das intenções, que piora tudo. Já vi isso acontecer, e o capítulo acerta o diagnóstico — o problema não é a pessoa, é a ausência de papéis claros.

O que ainda não tive é a disciplina que o capítulo estrutura: as três perguntas para declarar o incidente, os quatro papéis, o documento vivo. É o que estudo para aplicar — e venho praticando cenários de resposta em ferramentas que desenvolvo, para treinar o comando antes de precisar dele de verdade.

**Reduzir a fila eu fiz; comandar o incidente é o próximo passo.**

## Próximos capítulos

No próximo post, vou falar do **Capítulo 15: Cultura de postmortem** (_Postmortem Culture: Learning from Failure_). É onde o incidente vira aprendizado — e o erro deixa de ser motivo de culpa para virar fonte de melhoria.

Acompanhe a série pela página [/series/sre/](/series/sre/).
