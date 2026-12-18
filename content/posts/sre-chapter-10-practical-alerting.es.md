---
date: '2026-12-08T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Alertas prácticas'
translationKey: sre_chapter_10_practical_alerting
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-10.png
---

Este es el décimo post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). Después de cubrir la simplicidad, el libro pasa a la Parte III —las prácticas— y el [capítulo 10](https://sre.google/sre-book/practical-alerting/) abre con una bendición tradicional del SRE: **que fluyan las consultas y que el pager permanezca en silencio**.

## El pager en silencio es el objetivo

La frase es más que un deseo: es un objetivo de ingeniería. Un sistema de alertas que funciona bien casi no se dispara —solo llama a alguien cuando hay algo real, nuevo y accionable—. Un pager que suena todo el tiempo no es operación, es ruido, y el ruido deja de escucharse muy rápido.

El capítulo conecta las alertas con el monitoreo. El monitoreo es la base de la [jerarquía de necesidades de producción](https://sre.google/sre-book/monitoring-distributed-systems/); las alertas son la punta —la decisión de despertar a un humano—. Y esa decisión, mal calibrada, es costosa.

**Un pager en silencio no son alertas rotas; son alertas que solo se disparan cuando deben.**

## Alerta sobre el servicio, no sobre la máquina

En un sistema grande, recibir una alerta por la falla de una sola máquina es inaceptable: esos datos son demasiado ruidosos para ser accionables. Por eso los sistemas de Google se diseñaron para **agregar señales y podar los valores atípicos** —en lugar de vigilar pieza por pieza, monitoreas el servicio—.

El capítulo cuenta esta historia a través de la evolución de **Borgmon**, el sistema de monitoreo y alertas nacido junto a [Borg](https://sre.google/sre-book/production-environment/), el planificador de jobs de Google. En lugar de scripts de verificación, recolecta **series temporales** —métricas etiquetadas a lo largo del tiempo— y evalúa reglas sobre ellas. La idea central: puedes alertar sobre el **objetivo de servicio de alto nivel** y, aun así, conservar la granularidad para inspeccionar un componente específico cuando lo necesites.

**Agregar para decidir, profundizar para investigar.**

## Tres salidas, tres destinos

El capítulo divide lo que sale del monitoreo en tres carriles:

- **Page**: la alerta que despierta a la rotación de guardia. Solo para lo urgente y accionable.
- **Ticket**: lo que importa, pero puede esperar —cae en una cola—.
- **Log**: todo lo demás, guardado para análisis posterior.

La separación suena burocrática, pero es lo que evita que el pager se convierta en un basurero. Sin ella, todo se convierte en un page —y entonces ningún page vale nada—.

**Si todo es urgente, nada lo es.**

## Deja que la alerta madure

Las alertas "flapean": cambian de estado demasiado rápido. Un pico de un minuto dispara una regla, se recupera, se vuelve a disparar —y un humano recibe una ráfaga de mensajes sobre algo que ya pasó—.

La defensa es simple y aparece en la propia sintaxis de la regla: exigir una **duración mínima**. Una alerta solo se dispara si la condición se mantiene durante un período —normalmente al menos dos ciclos de evaluación—. En el ejemplo del capítulo, la regla espera a que la tasa de errores supere el **1% durante dos minutos** antes de despertar a nadie.

Hay un segundo filtro en ese mismo ejemplo: además de la proporción de errores, la regla exige un **volumen mínimo** de errores. Esa es la diferencia entre "está empeorando" y "está empeorando de una forma que importa".

**Una buena alerta tiene una duración mínima y un umbral que filtra lo transitorio.**

## Quién recibe qué

Disparar la alerta es solo la mitad del camino. **Alertmanager** —el servicio central que recibe las alertas de Borgmon— se encarga del enrutamiento: **inhibir** una alerta cuando ya hay una más importante activa, **deduplicar** el mismo problema que llega de distintas fuentes, y **distribuir o agrupar** las notificaciones según etiquetas.

Todo esto responde a la pregunta que recorre el capítulo: cada notificación debe ir al destino correcto —el page a la guardia, el ticket a una cola y el resto a un dashboard, sin molestar a nadie—.

Y este modelo no se quedó encerrado en Google: [**Prometheus**](https://prometheus.io) nació como el heredero de código abierto de Borgmon, con la misma idea de las series temporales como fuente de alertas.

**Las alertas sin enrutamiento se convierten en una tormenta; con enrutamiento, en un contrato.**

## Qué me llevo de este capítulo

En un cliente grande, construí un dashboard de **Zabbix + Grafana** en contenedores para dar una vista "en vivo" del entorno. El objetivo era exactamente la mitad proactiva de esa bendición: actuar antes de que el problema se convierta en una alerta o un ticket. Y funcionó —en una base de datos **Oracle**, el problema se detectó en el panel antes incluso de que generara una alerta y una solicitud de cambio—.

Ese es un pager en silencio ganado por las malas: cuanto más ves temprano y corriges en el origen, menos necesita dispararse la notificación. El capítulo me da un nombre y una estructura para algo que hacía por intuición.

Pero la otra mitad —la alerta en sí— siempre la traté de forma más simple. Mis alertas eran **umbrales sobre recursos** (CPU, memoria, disco), más cercanas a la "causa" que al "síntoma". No había agregación por servicio, ni una duración mínima deliberada, ni un enrutamiento formal entre page y ticket. La ingeniería de alertas que describe el capítulo es, para mí, un camino todavía en construcción —y por eso sigo desarrollando herramientas para practicar la calibración de umbrales y mantener el concepto claro, sin molestar a nadie de verdad—.

**Ya sabía actuar antes de la alerta; el capítulo me enseña a hacer que la alerta valga la pena cuando de verdad necesita existir.**

## Próximos capítulos

En el próximo post, hablaré del **Capítulo 11: Estar de guardia**. Es el capítulo sobre el lado humano del pager —cómo organizar la guardia sin quemar al equipo—.

Sigue la serie en [/series/sre/](/es/series/sre/).
