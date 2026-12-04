---
date: '2026-12-04T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Simplicidade'
translationKey: sre_chapter_09_simplicity
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-09.png
translation:
  url: /en/posts/sre-chapter-09-simplicity/
  text: English version
---

Este é o nono post da série sobre o livro [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). Depois de falar de release, o [capítulo 9](https://sre.google/sre-book/simplicity/) abre com uma frase que resume tudo: **o preço da confiabilidade é a busca da máxima simplicidade** (C.A.R. Hoare). É o capítulo que defende o "chato" como virtude.

## Estabilidade versus agilidade

Software é, por natureza, dinâmico e instável — só seria perfeitamente estável no vácuo. Se paramos de mudar o código, paramos de criar bugs; se congelamos a base de usuários, não precisamos escalar. Como o próprio capítulo resume, **o trabalho de SRE é manter agilidade e estabilidade em equilíbrio**.

Às vezes vale sacrificar estabilidade por agilidade. É o caso do *exploratory coding*: escrever código com prazo de validade, sabendo que a primeira tentativa serve para entender o problema e depois ser descartada. Código com data de expiração pode ser mais livre com testes, porque nunca vai para produção.

Mas, para a maioria dos sistemas, o que se quer é equilíbrio. E a experiência do Google mostra um resultado que contraria a intuição: **processos confiáveis aumentam a agilidade**. Rollouts rápidos e confiáveis tornam as mudanças mais fáceis de observar — um bug que aparece leva menos tempo para ser achado e corrigido.

**Confiabilidade e agilidade não são opostas; bem feitas, uma alimenta a outra.**

## A virtude do chato

Diferente de quase tudo na vida, "chato" é um elogio em software. Não queremos programas espontâneos e interessantes; queremos que eles sigam o roteiro e cumpram o objetivo de forma previsível. **Surpresa em produção é inimiga de SRE.**

Fred Brooks, no ensaio "No Silver Bullet", separa a complexidade essencial da acidental. A essencial é inerente ao problema e não pode ser removida. A acidental vem das escolhas de engenharia e pode ser eliminada — como escrever um servidor web em Java e ter que lidar com o impacto do garbage collector.

Com o objetivo de minimizar a complexidade acidental, o SRE deve empurrar de volta quando alguém introduz complexidade acidental nos sistemas, e eliminar constantemente a complexidade dos sistemas que assume.

**Complexidade essencial você aceita; a acidental você caça e elimina.**

## Cada linha nova é um passivo

Engenheiros se apegam ao próprio código. "E se a gente precisar disso depois?", "Por que não comentar o código em vez de apagar?" ou "Por que não deixar atrás de uma flag?". O capítulo é direto: são todas péssimas ideias. Código comentado vira distração; código morto atrás de uma flag sempre desligada é uma bomba-relógio — como no caso da [Knight Capital](https://www.sec.gov/newsroom/press-releases/2013-222).

Para um serviço que precisa ficar no ar 24/7, **cada linha nova de código é um passivo**. Por isso o SRE incentiva: garantir que todo código tenha propósito essencial, remover código morto rotineiramente e construir detecção de bloat nos testes.

Daí a métrica das "linhas negativas": um projeto menor é mais fácil de entender, de testar e costuma ter menos defeitos. O capítulo até brinca que algumas das melhores programações foram deletar milhares de linhas que não serviam mais.

**O código que você não escreve é o bug que não existe.**

*Leitura recomendada: o [relatório da SEC](https://www.sec.gov/litigation/admin/2013/34-70694.pdf) detalha o código descontinuado que ficou no sistema (Power Peg) e a perda de US$ 460 milhões em 45 minutos; há também o verbete na [Wikipedia](https://en.wikipedia.org/wiki/Knight_Capital_Group).*

## APIs mínimas e modularidade

Antoine de Saint-Exupéry escreveu que a perfeição não é quando não há mais nada a adicionar, e sim quando não há mais nada a tirar. Para APIs, isso é literal: **menos métodos e menos argumentos tornam a API mais fácil de entender** — e o esforço sobra para deixar os métodos que existem excelentes.

A mesma lógica vale para sistemas distribuídos: acoplamento frouxo entre binários (e entre binário e configuração) promove agilidade e estabilidade ao mesmo tempo. Um bug em um componente pode ser corrigido e enviado sem tocar no resto. Versionar APIs permite que cada parte evolua no seu próprio ritmo, em vez de forçar um push geral a cada feature.

O capítulo também cita os **protocol buffers** do Google, criados justamente para serem compatíveis para frente e para trás — modularidade aplicada ao formato dos dados.

**Menos superfície, mais foco: o que você não expõe, não precisa manter.**

## Release simples

Release simples costuma ser melhor que release complicado. É muito mais fácil medir o impacto de uma mudança do que de cem mudanças ao mesmo tempo. Se o desempenho piora após um lote de cem alterações, descobrir qual delas causou o problema exige muito mais trabalho.

A comparação do capítulo é com o gradient descent do aprendizado de máquina: **dar passos pequenos e verificar se cada passo melhora ou piora**. Em releases menores, avançamos mais rápido e com mais confiança, porque cada mudança é entendida isoladamente.

**Release em lotes pequenos: cada passo é entendido, e a confiança cresce junto.**

## O que eu levo deste capítulo

Num grande varejista brasileiro, vi o custo da complexidade acidental de perto. Produção e desenvolvimento dividiam o mesmo cluster Kubernetes. Na teoria, parecia eficiente: um só lugar para cuidar. Na prática, os dois ambientes disputavam os mesmos recursos de CPU, memória e disco — e quem pagava a conta era a produção, com incidentes reativos e queda de desempenho.

A solução não foi sofisticada; foi simples: **separar**. Criamos um cluster dedicado de produção (vCenter, máquinas virtuais e automação com Ansible/Kubespray), deixando o desenvolvimento no seu próprio cluster. A partir dali, cada ambiente passou a ter recursos dedicados e a mudança de um deixou de impactar o outro.

Olhando pelo capítulo, foi o "chato" vencendo o "esperto". Compartilhar tudo era complexidade acidental; isolar os ambientes removeu essa complexidade e devolveu disponibilidade. E, como o livro diz, tirar a complexidade não foi menos inovação — foi mais espaço para ela.

**Simplicidade não é fazer menos; é tirar o que não precisava estar ali.**

## Próximos capítulos

No próximo post, vou falar do **Capítulo 10: Alertas práticos** (_Practical Alerting_). É o capítulo sobre quando um alerta deve — e não deve — acordar uma pessoa.

Acompanhe a série pela página [/series/sre/](/series/sre/).
