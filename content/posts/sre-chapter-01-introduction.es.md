---
date: '2026-11-18T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Introducción'
translationKey: sre_chapter_01_introduction
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-01.png
---

Este es el primer post de una serie en la que recorreré [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/), capítulo a capítulo, conectando sus ideas con la realidad cotidiana de operar sistemas.

## Por qué empezar aquí

El capítulo 1 es corto, pero puede que sea el más importante de todos. Es donde el libro define qué significa realmente SRE y, más importante aún, **por qué Google sintió la necesidad de crear el rol en primer lugar**.

Antes de hablar de SLOs, alertas o postmortems, vale la pena entender el problema que SRE intenta resolver. Sin ese contexto, todo lo demás se convierte en un conjunto de recetas desconectadas.

## La forma tradicional de operar

Durante mucho tiempo, operar sistemas se trató esencialmente como un trabajo manual: los equipos de sysadmins cuidaban los servidores, respondían a incidentes, realizaban deploys y aplicaban correcciones "a mano".

El libro llama a esto el _enfoque de sysadmin_. Señala dos costos muy concretos de ese modelo:

- **Costo directo:** a medida que el sistema crece, se necesitan más personas para operarlo. Escalar las operaciones se convierte en una carrera de contratación, y el costo crece casi de forma lineal.
- **Costo indirecto:** existe una fricción natural entre el equipo de desarrollo (que quiere entregar rápido) y el equipo de operaciones (que quiere estabilidad). Cuando los objetivos divergen, circula la culpa y se erosiona la confianza.

En ese modelo, el trabajo operativo se ve como algo **separado de la ingeniería** y, peor aún, como algo que no mejora a través del código. Resuelves el mismo incidente una y otra vez, siempre a mano.

## La apuesta de Google

Google propuso un camino diferente. En lugar de contratar más operadores, contrató **ingenieros de software para gestionar las operaciones** y llamó a ese equipo Site Reliability Engineering.

La frase que abre el libro captura la inversión de la lógica:

> SRE es lo que ocurre cuando le pides a un ingeniero de software que diseñe un equipo de operaciones.

Atribuida a Ben Treynor Sloss (quien acuñó el término), esta definición lo cambia todo. Las operaciones dejan de ser un "mal necesario" y se convierten en un **problema de ingeniería**.

En la práctica, eso significa:

- tratar el trabajo operativo como software: automatizarlo, versionarlo y probarlo;
- aplicar las mismas buenas prácticas de ingeniería a la infraestructura;
- reducir el trabajo repetitivo (**toil**) para liberar tiempo para proyectos que realmente mejoren la confiabilidad.

El libro también menciona una división de tiempo que se volvió referencia: idealmente, los SREs dedican **como máximo el 50% de su tiempo al trabajo operativo** (on-call, incidentes, cambios) y el resto a la **ingeniería**: herramientas, automatización y mejoras estructurales. Si el toil empieza a devorar al equipo, algo está mal y necesita corregirse.

## Los principios que mantienen todo unido

El capítulo enumera los objetivos centrales de SRE. Vale la pena memorizarlos, porque casi todo el resto del libro es una expansión de ellos:

1. **Garantizar un enfoque duradero en la ingeniería**: las operaciones no pueden devorar al equipo; debe quedar tiempo para construir.
2. **Buscar la máxima velocidad de cambio sin violar el SLO de un servicio**: entregar rápido, pero dentro de un límite de confiabilidad acordado (el _error budget_).
3. **Monitoreo**: entender el comportamiento del sistema a través de señales, no solo de "chequeos" binarios.
4. **Respuesta a emergencias**: tener un proceso claro para cuando las cosas salen mal.
5. **Gestión de cambios**: cambiar de forma segura y predecible.
6. **Previsión de demanda y planificación de capacidad**: saber hacia dónde se dirige el sistema antes de que se rompa.
7. **Aprovisionamiento**: entregar recursos de forma consistente y automática.
8. **Eficiencia y rendimiento**: hacer más con menos, sin sacrificar la confiabilidad.

Observa que casi todo esto es **trabajo de ingeniería**, no "trabajo de apagar incendios". Esa es la esencia de la propuesta.

## Lo que me llevo de este capítulo

No conocía el término SRE cuando empecé a practicarlo. Fue en **Soluti**, todavía trabajando como analista de infraestructura, donde di mis primeros pasos, sin darme cuenta: al implementar gestión de configuración con Puppet, además de automatización y monitoreo con Zabbix y Rundeck, estaba, en la práctica, reduciendo el toil y tratando las operaciones como un problema de ingeniería.

En **2Com Consulting**, durante un breve paso, llegó la prueba más concreta de que esto funciona: automatizar un proceso costoso que solía tomar unos **tres días** en completarse, reduciéndolo a **unos pocos minutos**, siempre que el entorno del cliente estuviera preparado. Fue la primera vez que eliminé toil de verdad, y la primera vez que sentí el impacto de la disciplina en primera persona.

Llevé esas lecciones a **IBM** y, más tarde, a **Kyndryl**, gestionando entornos críticos para grandes clientes. Allí, el patrón se repitió: mejorar procesos y automatizar operaciones repetitivas (o que consumen mucho tiempo), convirtiendo días en minutos.

Las operaciones tradicionales me enseñaron a reaccionar. SRE me enseñó a **diseñar**. No se trata de ser más rápido durante el incidente; se trata de reducir la probabilidad de que ocurra y, cuando ocurra, tener un sistema que se recupere con intervención mínima.

También valoro la honestidad del modelo: nadie promete un 100% de disponibilidad. Lo que se negocia es **cuánta indisponibilidad es aceptable** y, a partir de ahí, cuánta velocidad de entrega "compras". Es un trade-off explícito, no un deseo vago.

## Próximos capítulos

En el próximo post, cubriré el **Capítulo 2: El entorno de producción en Google, desde la perspectiva de un SRE**. Es ahí donde el libro describe el ecosistema (Borg, Chubby, Bigtable y compañía) y empieza a nombrar las piezas que sostienen la confiabilidad.

Sigue la serie en [/series/sre/](/series/sre/).
