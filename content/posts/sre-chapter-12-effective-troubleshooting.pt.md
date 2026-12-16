---
date: '2026-12-16T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Troubleshooting eficaz'
translationKey: sre_chapter_12_effective_troubleshooting
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-12.png
translation:
  url: /en/posts/sre-chapter-12-effective-troubleshooting/
  text: English version
---

Este é o décimo segundo post da série sobre o livro [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). O [capítulo 12](https://sre.google/sre-book/effective-troubleshooting/) é sobre a habilidade mais subestimada da operação: **troubleshooting eficaz**. Se o capítulo 11 falou de quem atende o chamado, este fala do que acontece quando a investigação começa — e por que método vence faro.

## Método, não dom

Troubleshooting costuma ser tratado como talento inato: você tem ou não tem. O capítulo discorda. Ele é **aprendível e ensinável** — só parece mágica porque quem faz há anos internalizou o processo, como quem aprendeu a andar de bicicleta e não sabe mais explicar como.

Formalmente, o processo é o **método hipotético-dedutivo**: a partir das observações do sistema e do entendimento de como ele deveria funcionar, você levanta hipóteses de causa e as testa, iterando até achar a causa raiz. Há duas formas de testar: comparar o estado observado com a teoria, ou **tratar** o sistema de forma controlada e observar a reação.

**Troubleshooting não é dom; é o método científico aplicado a sistema quebrado.**

## As armadilhas clássicas

Se o método é simples, o que atrapalha é o raciocínio. O capítulo lista as armadilhas clássicas:

- **Olhar o sintoma errado**: perseguir métrica irrelevante e sair em caçada infrutífera.
- **Culpar o passado**: achar que, como já falhou uma vez por um motivo, deve ser o mesmo de novo.
- **Correlação espúria**: confundir coincidência com causa. Correlação não é causa.

A regra dos médicos vale para SRE: **quando ouvir cascos, pense em cavalos, não em zebras**. E, tudo o mais igual, prefira a explicação mais simples.

**Antes de correr atrás da causa rara, descarte a causa comum.**

## Primeiro, estancar o sangramento

Todo problema começa com um **relato**: o que deveria acontecer, o que aconteceu e, se possível, como reproduzir. No Google, todo incidente vira bug — mesmo os que chegam por mensagem — para criar um registro de investigação consultável depois.

Mas o primeiro instinto — sair caçando a causa raiz o mais rápido possível — é o errado. A prioridade é **fazer o sistema funcionar o melhor possível nas circunstâncias**: desviar tráfego, derrubar subsistemas, aliviar carga. Pilotos novatos aprendem: **primeiro, pilote o avião**.

**Estancar o sangramento vem antes de achar o culpado.**

## Examinar e diagnosticar

Para investigar, você precisa ver o que cada componente faz. Três ferramentas: **métricas** (séries temporais para achar onde o problema começou), **logs** (o que o processo fazia num dado instante) e **estado atual** (endpoints que expõem chamadas, taxas de erro e latência).

Com visibilidade, o diagnóstico segue três técnicas genéricas: **simplificar e reduzir** (dividir o sistema e conquistar, ou bissectar ao meio), **perguntar o quê, onde e por quê** (os "cinco porquês") e **o que mexeu por último** (sistema em movimento tende a continuar — até alguém mudar algo).

O caso do capítulo é exemplar: o **App Engine** — a plataforma como serviço da Google Cloud — ficou lento, e a suspeita de indexação parecia óbvia, até um rastreamento mostrar que até conteúdo estático estava lento. A correlação era **espúria**. A causa real: um scanner de segurança criou milhares de objetos de whitelist que o app passou a checar em toda requisição.

**A causa óbvia é a primeira a ser descartada.**

## Resultados negativos são magia

Testar hipóteses é, na prática, descartar as erradas. Um **resultado negativo** — o experimento que não saiu como esperado — não é fracasso: é uma certeza. Ele diz o que o sistema **não** é, e isso vale ouro para quem vier depois.

Por isso o capítulo pede: **publique os resultados negativos**. Microbenchmarks, antipadrões documentados e postmortems que dizem "tentamos X e não funcionou" aceleram a indústria inteira. Um documento de design que não menciona fracasso ou é filtrado demais ou foi feito sem rigor.

**Aprender o que não funciona também é progresso.**

## O que eu levo deste capítulo

Troubleshooting, para mim, sempre foi a parte mais artesanal da operação: parecia faro, não método. O capítulo me mostrou que faro, no fundo, é método internalizado — e que dá para escrever.

O caso que mais ecoa o capítulo é o da plataforma de saúde que ajudei a estabilizar. Participei de uma **investigação multidisciplinar** — operação, rede, DBA, aplicação e contas — para recuperar a estabilidade de uma plataforma que atendia cerca de **13 milhões de beneficiários**, sob **HIPAA** e restrição de orçamento.

O capítulo avisa que correlação não é causa, e que sistemas reais costumam ter várias causas somadas, não uma única. Foi exatamente o que a equipe encontrou ali: não havia um vilão só, havia três. Um processo legado com **vazamento de memória**; **TCP keepalive** configurado no load balancer; e um resto de código de desenvolvimento que chamava um serviço local inexistente, causando **timeouts de 2,4 segundos**. A descoberta só foi possível por causa do **monitoramento que implantei junto com a equipe** — a visão ao vivo que a investigação precisava.

Eliminar os três, um de cada vez, foi o "simplificar e reduzir" do capítulo na prática: dividir o problema e atacar cada causa separadamente. O resultado veio em número — taxa de erro de **43,6% para 0,2%** e sucesso de transação de **55,45% para 99,5%**, com **2.900 chamadas por minuto** e **181 ms** de resposta média.

O capítulo me deu o vocabulário para algo que eu fazia por instinto — o método hipotético-dedutivo, o "primeiro estancar o sangramento" e a honestidade de registrar o que não funcionou. O que ainda me falta é a disciplina do **postmortem blameless** documentado. É o próximo degrau, e sigo desenvolvendo ferramentas para aplicar o conhecimento e manter claro o conceito até lá.

**Eu tratava troubleshooting como faro; o capítulo me mostra que faro é método ainda não escrito.**

## Próximos capítulos

No próximo post, vou falar do **Capítulo 13: Resposta a emergências** (_Emergency Response_). É onde o incidente ganha comando, papéis e disciplina.

Acompanhe a série pela página [/series/sre/](/series/sre/).
