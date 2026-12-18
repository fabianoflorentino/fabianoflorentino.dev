---
date: '2026-11-21T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Objetivos de nivel de servicio'
translationKey: sre_chapter_04_service_level_objectives
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-04.png
---

Este es el cuarto post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). Después de introducir el error budget en el capítulo 3, el libro ahora formaliza el vocabulario que lo sostiene todo: **SLI, SLO y SLA**: cómo medir un servicio, qué objetivo fijar y qué ocurre si no se cumple el objetivo.

## La terminología: SLI, SLO y SLA

Tres acrónimos que la gente suele tratar como sinónimos y que el libro insiste en separar:

- **SLI** (indicador de nivel de servicio): la medida cuantitativa de algún aspecto del servicio: latencia de solicitudes, tasa de errores, throughput, disponibilidad.
- **SLO** (objetivo de nivel de servicio): la meta que el SLI debe cumplir. Por ejemplo, "la latencia promedio de las solicitudes de búsqueda debe ser inferior a 100 ms". La estructura natural es `SLI ≤ objetivo`.
- **SLA** (acuerdo de nivel de servicio): el contrato con el usuario y, sobre todo, la **consecuencia** si el SLO no se cumple (un reembolso, una penalización, la terminación).

La prueba rápida que da el libro para distinguir un SLO de un SLA: **"¿qué ocurre si no se cumple el objetivo?"**. Si no hay una consecuencia explícita, es un SLO. Y una observación honesta: casi todo el que habla de una "violación de SLA" en realidad está hablando de un SLO no cumplido.

El detalle importante: **SRE normalmente no construye SLAs**, eso es una decisión de negocio y legal. El rol de SRE es definir SLIs objetivos y ayudar a cumplir los SLOs para que la consecuencia nunca se active.

**El SLI es lo que mides; el SLO es el objetivo; el SLA es la promesa con un precio por romperla.**

## Qué medir: empieza por el usuario

El error clásico es medir todo lo que el sistema de monitoreo puede. El libro lo invierte: **empieza por lo que le importa al usuario y elige unos pocos indicadores**.

Los servicios se dividen en categorías:

- **Sistemas de servicio orientados al usuario** (como la búsqueda de Shakespeare): **disponibilidad** (¿se respondió la solicitud?), **latencia** (¿cuánto tardó?) y **throughput** (¿cuántas solicitudes por segundo?).
- **Sistemas de almacenamiento**: **latencia**, **disponibilidad** y **durabilidad** (¿los datos siguen ahí años después?).
- **Big data y pipelines**: **throughput** y **latencia de extremo a extremo**.
- **Todos** deberían preocuparse por la **corrección**: ¿se devolvió la respuesta correcta?

La disponibilidad, en la práctica, se convierte en la **tasa de éxito de las solicitudes**: la fracción de solicitudes bien formadas que tienen éxito. El capítulo señala que el 100% es imposible, y que los "nueves" son la abreviatura común: 99% son "2 nueves", 99.999% son "5 nueves". Google Compute Engine, por ejemplo, publica "tres nueves y medio": 99.95%.

**Un puñado de indicadores que reflejen al usuario gana a una pared de dashboards.**

## Recolección: servidor, cliente y la cola

Las métricas parecen simples hasta que piensas en cómo recolectarlas. La mayoría nacen del **lado del servidor** (Borgmon, Prometheus, análisis de logs). Pero medir solo el servidor oculta problemas que afectan a los usuarios: un JavaScript pesado en una página puede hacer que la búsqueda se sienta lenta para el cliente incluso cuando el backend es rápido. Por eso algunos SLIs necesitan recolección del **lado del cliente**.

La segunda preocupación es la **agregación**. El promedio oculta la cola: es totalmente posible que la mayoría de las solicitudes sean rápidas mientras que el 5% de ellas son **20 veces más lentas**. El libro recomienda trabajar con **percentiles** (p50, p99, p99.9) en lugar de promedios, y tratar las métricas como **distribuciones**, no como números sueltos. Un matiz técnico: no puedes asumir que tus datos son normales, y actuar sobre los valores atípicos sin revisar la distribución puede hacer que reinicies servidores en vano.

**El promedio es una forma cómoda de mentir sobre la latencia; usa percentiles.**

## Elegir el objetivo: menos es más

Fijar un SLO no es puramente técnico: tiene implicaciones de producto y de negocio. El libro ofrece cinco reglas:

1. **No copies el rendimiento actual**: adoptar el valor de hoy puede encerrarte en un sistema que exige un esfuerzo heroico.
2. **Mantenlo simple**: la agregación complicada oculta el cambio y es difícil de razonar.
3. **Evita los absolutos**: "infinitamente escalable" y "siempre disponible" no existen, y cuestan caro a cambio de nada.
4. **Ten la menor cantidad posible de SLOs**: si no puedes ganar una discusión de priorización citando un SLO, no vale la pena tenerlo.
5. **La perfección puede esperar**: empieza con un objetivo holgado y ajústalo a medida que aprendas; relajarlo después es doloroso.

En la práctica, el SLO es la palanca que prioriza el trabajo tanto de SRE como de producto. **Un SLO bien pensado es una forcing function legítima; uno mal pensado genera trabajo desperdiciado.**

## Chubby: cuando ser demasiado bueno se convierte en un problema

La historia más contraintuitiva del capítulo. **Chubby**, el servicio de bloqueo distribuido de Google, que ya apareció en el capítulo 2, es tan confiable que los equipos empezaron a **depender de él, asumiendo que nunca se caería**. La alta disponibilidad se convirtió en una falsa sensación de seguridad: cuando Chubby se caía (rara vez), arrastraba una cascada de servicios que no podían funcionar sin él.

La solución de Google es brillante y un poco aterradora: **Chubby cumple su SLO, pero no debe superarlo de forma significativa**. Si ninguna falla real hizo caer la disponibilidad por debajo del objetivo en un trimestre, SRE **sintetiza una caída controlada**: baja el sistema deliberadamente para expulsar las dependencias irrazonables poco después de que se añadan. ([descripción completa en el libro](https://sre.google/sre-book/service-level-objectives/#xref_risk-management_global-chubby-planned-outage))

Esto une dos lecciones del capítulo: **no sobrecumplas** (los usuarios se basan en la realidad, no en lo que prometiste) y **mantén un margen de seguridad interno** mayor que el publicado.

## Lo que me llevo de este capítulo

Este es uno de los capítulos que más me puso en evidencia, y una de las razones por las que escribo esta serie.

**Nunca definí un SLO formal en mi carrera.** Operé casi 200 servicios y máquinas virtuales en un clúster de VMware en **Soluti**, monitoreando con Zabbix: CPU, memoria, disco. La palabra "disponibilidad" estuvo en mi vocabulario todo el tiempo, pero era **intuición, no un indicador**. Zabbix medía la salud de los recursos, que es un proxy de la salud; no medía lo que sienten los usuarios: tasa de éxito, latencia en el extremo del cliente. Y sin un SLO publicado, las expectativas seguían implícitas, exactamente el escenario que el capítulo advierte: cada uno cree lo que le conviene.

En mis roles más recientes, definir SLIs, SLOs y SLAs tampoco pasa directamente por mí o por el equipo. Atendemos a una variedad de clientes con **requisitos de cumplimiento muy diferentes**, y algunos exigen que estas métricas las definan **equipos específicos u organismos reguladores**, lo que limita cuánto podemos influir en esos parámetros. Lo que queda en nuestras manos es **monitorear y analizar los datos**: medir si se cumple el estándar y buscar la mejora continua. **Si el objetivo se fija en otro lugar, medir y mejorar sigue siendo ingeniería.**

Para mí, el capítulo 4 marca el paso **de las operaciones a la ingeniería**: de "manténlo en pie" a "mide y negocia qué significa 'en pie'". Es el puente entre lo que solía hacer y lo que quiero hacer, por eso va a mi lista de aprendizaje continuo.

La idea que más cambia mi postura: **no necesitas prometer el 100%; necesitas prometer un número y cumplirlo, sin superarlo tanto que te conviertas en una dependencia.** La disponibilidad es un contrato, no una virtud.

Como parte de mi aprendizaje continuo, he estado construyendo algunos proyectos de código abierto para practicar y entender estas disciplinas, y para afinar el conocimiento de modo que, cuando necesite aplicarlo, pueda hacerlo de la forma más correcta posible.

Es el caso del SLO. En **srectl**, puedo definir SLIs reales (latencia y tasa de errores para una app de ejemplo), fijar un SLO e instrumentar un **error budget burn** para ver cómo se agota el presupuesto, convirtiendo la teoría de este capítulo en algo que ejecuto, no solo que leo.

Si quieres verlos (y, por qué no, usarlos para practicar también), todos están abiertos en GitHub:

- [**srectl**](https://github.com/fabianoflorentino/srectl): un entorno local de entrenamiento en SRE, DevOps y Platform Engineering, en Go, con Kubernetes, Argo CD y el stack LGTM (Loki, Grafana, Tempo y Mimir).
- [**seraph**](https://github.com/fabianoflorentino/seraph): un panel de estado independiente y sin anuncios que lee las páginas de estado oficiales y publica el estado de tus servicios; el lugar natural donde un SLO se convierte en algo publicado.
- [**certificate-validate**](https://github.com/fabianoflorentino/certificate-validate): una herramienta de validación de certificados SSL/TLS, un SLI concreto disfrazado: un certificado caducado es un servicio no disponible para el usuario.
- [**fraudctl**](https://github.com/fabianoflorentino/fraudctl): una API en Go que recibe pagos y analiza si son fraudulentos o no; compitió en la **Rinha de Backend** de este año y quedó en el puesto **19**. Un gran campo de pruebas para los SLIs del capítulo (latencia, tasa de errores, disponibilidad) — [ranking de la competición](https://rinhadebackend.com.br/).

Estos proyectos fueron la forma que encontré de convertir la lectura en habilidad.

## Próximos capítulos

En el próximo post, cubriré el **Capítulo 5: Eliminar el toil**. Es el capítulo que nombra el trabajo manual y repetitivo que no crea valor y que, en mi historia, es lo que me empujó hacia Puppet y Ansible.

Sigue la serie en [/series/sre/](/series/sre/).
