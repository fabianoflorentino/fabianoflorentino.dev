---
date: '2026-11-26T00:00:00Z'
draft: false
title: "Site Reliability Engineering: lo que hemos cubierto hasta ahora"
translationKey: sre_series_review_chapters_1_7
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-review.png
---

Después de siete capítulos, vale la pena mirar hacia atrás antes de continuar. Este post es una pausa entre el capítulo 7 y el capítulo 8: una oportunidad para revisitar el camino, conectar los conceptos y entender qué cambió en mi percepción de Site Reliability Engineering.

El libro de Google [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/) fue la base de esta serie. A lo largo de los capítulos, cubrimos los fundamentos presentados en él: empezamos entendiendo por qué surgió SRE, pasamos por la arquitectura de los entornos de producción y llegamos a temas como la gestión de riesgos, los objetivos de nivel de servicio, el toil, la monitorización y la automatización.

Más que aprender herramientas o memorizar conceptos, la lectura me hizo mirar algunas experiencias profesionales de otra forma. Prácticas que ya adoptaba ganaron una base más clara, mientras que otras revelaron lagunas que todavía necesito desarrollar.

Antes de avanzar hacia Release Engineering, vale la pena entender cómo encajan estas piezas.

## Lo que hemos cubierto hasta ahora

[Capítulo 1: Introducción](/es/posts/sre-chapter-01-introduction/) presentó la idea que sostiene toda la serie: ¿qué cambia cuando la operación se trata como ingeniería?

Google propuso un cambio de enfoque. En lugar de escalar la operación simplemente añadiendo personas, comenzó a aplicar ingeniería de software a los problemas operacionales. Reducir el trabajo operacional repetitivo — *toil* — y dedicar al menos el 50% del tiempo a la ingeniería son consecuencias de esa filosofía.

[Capítulo 2: El entorno de producción](/es/posts/sre-chapter-02-production-environment/) mostró dónde ocurre esa filosofía. Borg, Colossus, Bigtable, Spanner, Jupiter, Chubby y Borgmon no son solo tecnologías aisladas. Son componentes de una arquitectura construida para operar a gran escala, considerando que las fallas de hardware, software y red forman parte de la realidad.

La lección principal fue entender que la confiabilidad no depende de máquinas que nunca fallan, sino de una arquitectura capaz de asumir las fallas y seguir funcionando.

[Capítulos 3 y 4](/es/posts/sre-chapter-03-embracing-risk/) profundizaron la relación entre confiabilidad y riesgo.

En el capítulo 3, *Embracing Risk*, el libro cuestiona una idea bastante común: la disponibilidad del 100% no siempre es el mejor objetivo. La confiabilidad tiene un costo, y cada nuevo nivel de disponibilidad exige inversiones que pueden comprometer la velocidad de desarrollo y la entrega de funcionalidades.

El *error budget* aparece como una forma objetiva de equilibrar esas necesidades, permitiendo que producto y operaciones tomen decisiones a partir del mismo indicador.

En el capítulo 4, [Service Level Objectives](/es/posts/sre-chapter-04-service-level-objectives/), ese razonamiento gana una estructura más clara. SLI, SLO y SLA dejan de ser siglas usadas de forma intercambiable y pasan a representar cosas distintas: qué medimos, qué objetivo queremos alcanzar y qué compromiso asumimos con el usuario.

Otro punto importante fue entender que medir todo no significa medir bien. Los indicadores necesitan representar la experiencia del usuario, y los objetivos deben ser simples, relevantes y posibles de seguir.

[Capítulos 5 y 6](/es/posts/sre-chapter-05-eliminating-toil/) llevaron la discusión al trabajo diario de las personas que operan sistemas.

En *Eliminating Toil*, el capítulo 5, aprendemos que el toil no es simplemente trabajo repetitivo o desagradable. Es trabajo operacional que tiende a ser manual, repetitivo, automatizable, táctico, sin valor duradero y que crece con el servicio.

El capítulo 6, [Monitoring Distributed Systems](/es/posts/sre-chapter-06-monitoring-distributed-systems/), mostró cómo convertir datos en decisiones. Las cuatro señales doradas — latencia, tráfico, errores y saturación — ayudan a entender el comportamiento del servicio, mientras que la distinción entre white-box y black-box muestra por qué observar la infraestructura no es necesariamente lo mismo que observar la experiencia del usuario.

También dejó una pregunta que vale la pena llevar a cualquier entorno de producción: ¿esto realmente merece despertar a alguien a las 3 a.m.?

Finalmente, el [capítulo 7: The Evolution of Automation at Google](/es/posts/sre-chapter-07-evolution-of-automation/) mostró que automatizar no significa necesariamente alcanzar la madurez operacional.

El capítulo presenta una evolución que va desde la ejecución manual hasta sistemas capaces de identificar problemas y recuperarse sin intervención humana. La diferencia entre automatización y autonomía es importante: automatizar una tarea es distinto de construir un sistema que ya no necesite esa tarea.

La lectura también trajo una advertencia: la automatización sin comprensión puede multiplicar errores a escala. Por eso necesita tratarse como software, con versionado, tests, idempotencia, observabilidad y mecanismos de seguridad.

## Lo que conecta estos capítulos

Leer los siete capítulos en secuencia facilita ver que SRE no es un conjunto de prácticas independientes. Hay una relación entre todas ellas.

Todo empieza por entender el entorno y aceptar que las fallas forman parte de los sistemas distribuidos. A partir de ahí, necesitamos definir cuánto riesgo estamos dispuestos a asumir y convertir esa decisión en objetivos medibles a través de SLIs, SLOs y error budgets.

Con los objetivos definidos, la monitorización nos permite seguir el comportamiento del servicio, identificar problemas y entender si la experiencia del usuario está dentro de lo esperado.

Al mismo tiempo, necesitamos reducir el trabajo operacional repetitivo. Un equipo que pasa todo su tiempo manteniendo sistemas funcionando no puede dedicar el mismo esfuerzo a mejorar esos sistemas.

Ahí entra la automatización como herramienta de ingeniería. No solo para ejecutar tareas más rápido, sino para reducir la intervención humana, estandarizar procesos y construir sistemas capaces de manejar fallas de forma predecible.

Estas prácticas se complementan entre sí:

- **Confiabilidad** define lo que necesitamos preservar.
- **SLIs y SLOs** establecen cómo medir y qué objetivo perseguir.
- **Monitorización** nos permite entender el comportamiento del sistema.
- **Reducción del toil** devuelve tiempo al trabajo de ingeniería.
- **Automatización** reduce las intervenciones y estandariza las operaciones.
- **Autonomía** representa la evolución de sistemas capaces de operar y recuperarse dentro de límites seguros.

Ninguno de estos elementos resuelve todo por sí solo.

Un SLO sin monitorización es solo una intención. La monitorización sin objetivos claros puede generar una cantidad enorme de datos sin ayudar a las decisiones. La automatización sin comprensión puede acelerar una falla. Y un equipo sin tiempo para la ingeniería termina solo sosteniendo los problemas existentes.

**SRE conecta estas prácticas en torno a un objetivo: construir y operar sistemas confiables sin convertir la operación en trabajo exclusivamente manual.**

## Lo que me llevo de estos siete capítulos

Cuando empecé a leer el libro, mi identificación con SRE vino principalmente de las experiencias que ya tenía con infraestructura, monitorización y automatización. Muchos de los problemas presentados no eran nuevos para mí. Ya había enfrentado situaciones similares en diferentes entornos y organizaciones.

La diferencia es que, a lo largo de los capítulos, empecé a ver esas experiencias desde otra perspectiva.

En **Soluti**, empecé como analista de infraestructura, cuidando servidores físicos uno por uno. El primer gran cambio fue virtualizar ese entorno, que creció de poco más de 20 servidores a aproximadamente 150, llegando más tarde a cerca de 200 servicios y máquinas virtuales. Después vinieron Zabbix, Puppet y la automatización de configuración y release.

En ese momento, mi objetivo era mejorar la administración del entorno, aprovechar mejor los recursos y reducir el trabajo manual. Hoy puedo identificar en esas decisiones algunos de los fundamentos presentados en el libro: estandarización, reducción del toil y tratar la infraestructura como algo que puede gestionarse mediante software.

En **2Com Consulting**, la evolución vino principalmente de la necesidad de escalar. Procesos que dependían de scripts en Shell y configuraciones manuales se estructuraron en roles y playbooks de Ansible. La entrega de monitorización, que antes tomaba días, pasó a ocurrir en aproximadamente **30–40 minutos**. La cola de tickets cayó **más del 60%**, y el backlog de entregas se eliminó, atendiendo a una base de aproximadamente **700 clientes**.

Fue una experiencia importante para entender que la automatización no es solo ahorro de tiempo. Cambia la capacidad de un equipo para atender demandas, estandarizar entornos y mantener la calidad de la entrega a medida que la operación crece.

En **IBM** y más tarde en **Kyndryl**, empecé a trabajar en entornos críticos para grandes clientes, con tecnologías, requisitos operacionales y necesidades de confiabilidad distintos. La monitorización, la automatización y las plataformas de operaciones siguieron formando parte de mi trabajo, pero la escala y la complejidad trajeron otros desafíos.

Más recientemente, mi trabajo también se acercó a la ingeniería de software, trabajando con Go, APIs y sistemas distribuidos, incluyendo plataformas de automatización que necesitan ejecutar procesos a gran escala.

Mirando esa trayectoria, me doy cuenta de que el cambio no ocurrió de una herramienta a otra. Fue una evolución en la forma de pensar los sistemas: de mantener servidores funcionando a entender los servicios, su comportamiento, sus dependencias y el impacto que una falla puede causar.

Pero la lectura también dejó algunas lagunas bastante claras.

**Automaticé procesos, pero no medí formalmente el toil. Monitoreé la infraestructura, pero no siempre pude medir la experiencia del usuario. Busqué disponibilidad, pero no trabajé con SLOs formalmente definidos.**

Esas constataciones no disminuyen el valor de las experiencias anteriores. Al contrario, ayudan a entender qué estaba haciendo, por qué lo estaba haciendo y cómo podría haberlo hecho mejor.

Es una de las contribuciones más importantes de esta lectura: no solo reconocer lo que ya practicamos, sino identificar lo que aún necesitamos desarrollar.

**El mercado convirtió SRE en un rol profesional, pero para mí representa principalmente una disciplina de ingeniería: estudiar continuamente, aplicar los principios y asumir la responsabilidad por la confiabilidad de los sistemas.**

## Aprendizaje continuo

No todo lo que quiero practicar cabe en el trabajo del día a día. Así que buena parte de mi estudio también ocurre en un laboratorio, a través de pequeños proyectos desarrollados para experimentar, equivocarme sin consecuencias en producción y entender cómo funcionan los conceptos en la práctica.

Algunos proyectos open source nacieron exactamente de esa necesidad de convertir la lectura en experiencia.

[**srectl**](https://github.com/fabianoflorentino/srectl) es un entorno de entrenamiento local para SRE, DevOps y Platform Engineering, desarrollado en Go, con Kubernetes, Argo CD y el stack LGTM. Es donde puedo experimentar con SLIs, SLOs, error budgets y observabilidad en un entorno controlado.

[**seraph**](https://github.com/fabianoflorentino/seraph) surgió de la idea de construir un panel de estado independiente que consulta páginas de estado oficiales y presenta el estado de los servicios. Es una forma de explorar la disponibilidad y la comunicación del estado operacional.

[**certificate-validate**](https://github.com/fabianoflorentino/certificate-validate) trabaja con un indicador muy concreto: la validez de los certificados SSL/TLS. Un certificado vencido puede dejar un servicio inaccesible, incluso cuando todos sus componentes parecen funcionar con normalidad.

[**fraudctl**](https://github.com/fabianoflorentino/fraudctl) es una API en Go que recibe pagos y analiza posibles fraudes. El proyecto participó en la Rinha de Backend de este año, quedando en el 19.º lugar, y también funciona como campo de pruebas de latencia, tasa de error y disponibilidad en una aplicación real.

Cada proyecto representa una oportunidad distinta de poner en práctica conceptos que aparecen a lo largo de la serie.

Ninguno de ellos es un producto terminado, y esa nunca fue la intención. Son proyectos de estudio, experimentación y aprendizaje continuo. El objetivo es construir algo concreto, probar hipótesis y entender los problemas que aparecen cuando dejamos la teoría.

**La teoría solo se convierte en disciplina cuando encuentra un sistema en el que practicar.**

## Lo que viene

Siete capítulos después, tengo una visión más estructurada de SRE, pero también una lista más larga de cosas que quiero aprender y experimentar.

Todavía necesito profundizar en la definición y el seguimiento de SLOs, mejorar la instrumentación de mis proyectos, explorar prácticas de respuesta a incidentes y entender mejor cómo construir sistemas con mayor autonomía operacional.

Y es exactamente por eso que la lectura sigue teniendo sentido.

En el próximo post, entraremos al **Capítulo 8: Release Engineering**.

Hasta ahora, hablamos de confiabilidad, riesgo, monitorización y automatización. Ahora el libro aborda cómo organizar el proceso de entrega de software para que los releases sean predecibles, reproducibles y confiables.

Después de todo, desplegar una aplicación es solo parte del proceso. Garantizar que una nueva versión llegue a producción de forma segura exige ingeniería.

Sigue la serie en [/es/series/sre/](/es/series/sre/).
