---
date: '2026-12-13T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Estar de guardia'
translationKey: sre_chapter_11_being_on_call
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-11.png
---

Este es el undécimo post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). El [capítulo 11](https://sre.google/sre-book/being-on-call/) trata sobre el **lado humano del pager**: estar de guardia. Si el capítulo 10 enseñó a calibrar la alerta, este trata de quién la responde —y cómo organizar la guardia sin quemar al equipo—.

## La guardia como ingeniería

Estar de guardia no es exclusivo de TI: médicos, ingenieros y pilotos viven de guardia. En operaciones, sin embargo, la guardia recaía históricamente en equipos dedicados de **Ops** —personas cuyo trabajo era mantener el servicio sano—. En Google, esa responsabilidad pertenece a los **SRE**, y la diferencia se reduce a una regla simple: al menos el **50% del tiempo de un SRE** se dedica a ingeniería, no a apagar incendios.

La guardia es necesaria, pero es un medio, no un fin. La ingeniería es lo que evita que la guardia se vuelva insostenible.

**La guardia que perdura es la guardia rodeada de ingeniería por todos lados.**

## La vida de un ingeniero de guardia

Cuando está de guardia, el ingeniero responde a los pages en cuestión de **minutos** —en tiempos acordados con el equipo: **5 minutos** para servicios críticos de cara al usuario, **30 minutos** para sistemas menos sensibles—. El tiempo de respuesta no es arbitrario: deriva de la disponibilidad que prometiste.

El capítulo da un ejemplo directo: un servicio que necesita **99.99%** de disponibilidad solo puede estar caído **~13 minutos por trimestre** (ver la [tabla de los nueves](https://sre.google/sre-book/availability-table/)). Si ese es el SLO, el tiempo de reacción tiene que ser del orden de minutos. Para sistemas con SLO más holgados, la reacción puede ser del orden de decenas de minutos.

Una vez recibido el page, el ingeniero **hace triaje** y trabaja hacia la resolución, involucrando a otros y escalando según sea necesario. Muchos equipos manejan rotaciones **primaria y secundaria**: la primaria atiende los pages, la secundaria cubre lo que la primaria pierde o los eventos no urgentes.

**El tiempo de respuesta de guardia es una función de la disponibilidad que prometiste —no de la urgencia del momento—.**

## Guardia equilibrada

La parte más difícil del capítulo es la matemática del equilibrio. La carga de guardia tiene **cantidad** y **calidad**, y los managers deben sostener ambas:

- **Cantidad**: como máximo **25%** del tiempo de guardia, hasta **25%** en otro trabajo operativo y **50%** en ingeniería. Esa matemática fija el tamaño mínimo del equipo: **ocho ingenieros** para un equipo de un solo sitio, **seis** para uno multi-sitio.
- **Calidad**: un incidente cuesta en promedio **6 horas** (análisis de causa raíz, remediación, postmortem). Así que el tope es **2 incidentes por turno de 12 horas** —y la distribución ideal de pages es cercana a cero la mayoría de los días—.

También hay **compensación**: tiempo libre o dinero, limitada como proporción del salario. El tope no es burocracia —es un límite práctico a cuánta guardia asume una sola persona—.

**La guardia sin tope se convierte en burnout; con tope, en algo sostenible.**

## Sentirse seguro

Un incidente no es momento de improvisar. La investigación citada en el capítulo separa dos modos de pensar: el **intuitivo y automático**, y el **racional y deliberado**. En plena caída de un sistema complejo, el segundo da mejores resultados —pero el estrés te empuja hacia el primero—.

Las hormonas del estrés como el **cortisol** favorecen la acción inmediata y el abuso de las **heurísticas**: si el mismo page se disparó cuatro veces esta semana y tres fueron del mismo sistema externo, es tentador asumir que el cuarto es igual. Eso es **sesgo de confirmación** —y lleva a un ingeniero a perseguir una hipótesis equivocada desde el inicio—.

La defensa del capítulo es institucional, no individual: **rutas de escalamiento claras**, **procedimientos de gestión de incidentes bien definidos** y una **cultura de postmortem sin culpas**. No es el coraje lo que sostiene al ingeniero de guardia —es la estructura—.

**Bajo estrés, el ingeniero se apoya en la estructura, no en la intuición.**

## La carga operativa de ambos extremos

La guardia tiene dos riesgos opuestos. La **sobrecarga** ocurre cuando el trabajo operativo supera el límite —y una causa clásica es el **monitoreo mal configurado**: demasiados pages, duplicados, no accionables—. El objetivo es acercarse a una **relación 1:1 de alertas por incidente**. Cuando el equipo no puede más, existe incluso la opción radical de **"devolver el pager"** al equipo de desarrollo hasta que el servicio vuelva a ser sostenible.

La **subcarga** es el riesgo silencioso: una guardia demasiado tranquila, y el ingeniero pierde contacto con producción. La defensa es dimensionar el equipo para que todos estén de guardia **una o dos veces por trimestre**, y entrenar con ejercicios como la **"Rueda de la Mala Suerte"** y el evento anual de recuperación ante desastres de Google, **DiRT**.

**Tan peligroso como que te despierten constantemente es que nunca te despierten.**

## Qué me llevo de este capítulo

La guardia que conocí durante catorce años de operaciones era la tradicional: estar en standby, responder a lo que surgiera, sin rotación formal, sin tiempo de respuesta ligado al SLO y sin ninguna de las matemáticas de equilibrio que hace este capítulo. Funcionaba a base de fuerza de voluntad —y la fuerza de voluntad tiene un límite—.

Lo que más me impactó fue la regla del **50% de ingeniería**. Sin saber llamarlo así, es exactamente lo que hice al reemplazar el trabajo manual con **Puppet** y **Ansible**: recortar el toil para liberar tiempo de ingeniería. Los días se volvieron minutos y la fila de tickets bajó un **60%** —en la práctica, estaba reduciendo la carga operativa de la guardia sin ponerle nombre—.

La parte de "sentirse seguro" también me llegó: he vivido el impulso de repetir la última solución que funcionó en lugar de detenerme a razonar. El capítulo me da la herramienta que me faltaba —**estructura, no intuición**— y me muestra lo que todavía no tengo: una rotación equilibrada, tiempos de respuesta derivados de los SLO y el concepto de devolver el pager. Son disciplinas que estoy estudiando para aplicar en el futuro. Con ese fin, sigo desarrollando herramientas que me ayuden a aplicar el conocimiento y mantener el concepto claro —como entrenar simulacros de incidentes al estilo de la "Rueda de la Mala Suerte" sin esperar un incidente real—.

**Sabía cómo soportar la guardia; el capítulo me enseña a dimensionarla.**

## Próximos capítulos

En el próximo post, hablaré del **Capítulo 12: Troubleshooting eficaz**. Es el capítulo que convierte la investigación de incidentes en un método.

Sigue la serie en [/series/sre/](/es/series/sre/).
