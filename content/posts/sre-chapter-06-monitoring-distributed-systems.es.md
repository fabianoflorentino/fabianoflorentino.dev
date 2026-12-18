---
date: '2026-11-24T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Monitoreo de sistemas distribuidos'
translationKey: sre_chapter_06_monitoring_distributed_systems
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-06.png
---

Este es el sexto post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). Después de cubrir el toil, el libro llega al capítulo que convierte la señal en una decisión. El [Capítulo 6](https://sre.google/sre-book/monitoring-distributed-systems/) empieza con una pregunta simple e incómoda: **¿qué merece despertar a alguien a las 3 de la mañana?**

## El monitoreo no es quedarse mirando una gráfica

El capítulo empieza separando vocabulario que mucha gente usa como sinónimos:

- **Monitoreo**: recopilar, procesar, agregar y mostrar datos cuantitativos en tiempo real sobre el sistema.
- **White-box (caja blanca)**: métricas expuestas por el interior del sistema: logs, endpoints, estadísticas internas.
- **Black-box (caja negra)**: probar el comportamiento visible externamente, tal como lo vería un usuario.
- **Dashboard**: una vista resumida de las señales más importantes del servicio.
- **Alerta**: una notificación para un humano, que puede convertirse en un ticket, un correo electrónico o un **page**.

Esa última distinción importa. Un **page** es la alerta que realmente interrumpe a alguien. Los correos y los tickets pueden esperar; un page no. Y los pages son caros: interrumpen el trabajo, el descanso y el sueño. Cuando se vuelven rutina, la gente empieza a ignorarlos, a ojearlos o a silenciarlos, incluido el page que sí importaba.

El capítulo también nos recuerda por qué monitoreamos: para ver tendencias a largo plazo, comparar periodos o experimentos, alertar, construir dashboards e investigar incidentes después de que ocurren. El monitoreo es trabajo de ingeniería: un equipo de 10–12 SREs suele tener una o dos personas dedicadas a ello, y nadie debería estar "mirando fijamente una pantalla" esperando un problema.

**Un dashboard no es monitoreo; es una ventana hacia él. Si nadie observa y nada se dispara, el sistema está solo.**

## Las cuatro señales doradas

Si solo puedes medir cuatro cosas de un sistema orientado al usuario, mide estas: **latencia, tráfico, errores y saturación**.

- **Latencia**: el tiempo que lleva atender una solicitud. Separa la latencia de las solicitudes exitosas de la latencia de las fallidas. Un error rápido no es bueno, pero un error lento es aún peor.
- **Tráfico**: cuánta demanda está recibiendo el sistema. Puede ser solicitudes por segundo, sesiones concurrentes, I/O o transacciones.
- **Errores**: la tasa de solicitudes que fallan, ya sea explícita, implícita o por política. Un HTTP 200 con el contenido equivocado sigue siendo un error.
- **Saturación**: qué tan lleno está el servicio. Observa el recurso más limitado y recuerda que muchos sistemas se degradan antes de llegar al 100%.

El capítulo también señala que la latencia suele ser la primera señal de saturación. Y la saturación no es solo cosa del presente: "el disco se llenará en cuatro horas" es tan útil como "el disco está lleno".

**Cuatro señales bien medidas cubren el servicio mejor que doscientas gráficas sin dueño.**

## Los promedios mienten; vigila la cola

El promedio es cómodo y casi siempre engañoso. Un servicio con una latencia promedio de 100 ms puede tener el 1% de las solicitudes tardando 5 segundos. Si el usuario depende de varios servicios para renderizar una página, el percentil 99 de un backend se convierte fácilmente en la mediana de la experiencia final.

Por eso el capítulo recomienda histogramas de latencia, no solo promedios. En lugar de preguntar "¿cuál fue la latencia promedio?", pregunta "¿cuántas solicitudes cayeron en cada cubo?". Cubos aproximadamente exponenciales — 0–10 ms, 10–30 ms, 30–100 ms, 100–300 ms — muestran la distribución sin ocultar la cola.

La resolución de la medición también importa. Una CPU medida una vez por minuto puede pasar por alto picos cortos que destruyen la latencia. Una sonda de disponibilidad cada segundo es excesiva para un servicio que apunta al 99.9% de disponibilidad. La recolección, el almacenamiento y el análisis cuestan dinero; a veces vale la pena muestrear en el servidor y agregar después.

**Si solo miras el promedio, estás monitoreando a un usuario que no existe.**

## Los pages son caros; las alertas son un contrato

El capítulo traza una distinción que debería estar en todo runbook: un **síntoma** es lo que está roto; una **causa** es el porqué. El monitoreo debe responder ambas preguntas, pero con roles diferentes.

Para el **paging**, prioriza la **black-box**: el problema ya está ocurriendo y afectando a los usuarios. La white-box es excelente para detectar problemas inminentes, fallas enmascaradas por reintentos y para depurar. Pero la white-box también crea ruido: una CPU alta no siempre significa que los usuarios estén sufriendo.

Antes de crear una alerta, el capítulo sugiere preguntar:

- ¿Detecta una condición urgente, accionable y visible para los usuarios?
- ¿Podré ignorarla alguna vez, sabiendo que es benigna? Si es así, ¿por qué existe?
- ¿Indica impacto real, o solo un recurso ocupado?
- ¿Hay alguna acción que pueda tomar? ¿Puede automatizarse esa acción?
- ¿Ya se está enviando un page a otra persona por el mismo problema?

La filosofía es estricta: **todo page debe ser urgente, accionable, requerir inteligencia y abordar un problema novedoso**. Si la respuesta es siempre la misma, eso no es un page: es automatización que falta. Las alertas por correo, en este contexto, tienen un valor limitado y pronto se convierten en ruido; mejor ponerlas en un dashboard de problemas subcríticos.

**Si un page no requiere pensar, debería ser automatización; si no requiere acción, no debería ser un page.**

## Suficientemente simple

El monitoreo es fácil de complicar. El capítulo advierte contra demasiadas reglas, demasiadas dependencias y demasiados dashboards. Las jerarquías de dependencias complejas ("si la base de datos está lenta, no alertes por el sitio web") envejecen mal en sistemas que cambian todo el tiempo.

La recomendación es mantener la ruta crítica simple y comprensible:

- Las reglas que detectan incidentes reales con más frecuencia deberían ser las más simples y predecibles.
- La recolección, la agregación y las alertas que rara vez se usan son candidatas a eliminarse.
- Las métricas que no aparecen en ningún dashboard y no disparan ninguna alerta también son candidatas.
- El monitoreo no debería convertirse en una mezcla de profiling, depuración de procesos, logs, tracing y pruebas de carga. Integra mediante APIs claras, no con un sistema gigante.

El caso de [**Bigtable**](https://sre.google/sre-book/monitoring-distributed-systems/#bigtable-sre-a-tale-of-over-alerting-dbsXtjSM), la base de datos distribuida de Google, muestra el costo del exceso. El equipo recibía alertas en grandes volúmenes, perdía tiempo clasificando ruido y a veces pasaba por alto el problema que realmente afectaba a los usuarios. La solución fue bajar temporalmente el objetivo de SLO, desactivar las alertas por correo y usar el respiro para arreglar la causa raíz. El caso de [**Gmail**](https://sre.google/sre-book/monitoring-distributed-systems/#gmail-predictable-scriptable-responses-from-humans-BVs1h4SD), el servicio de correo de Google, muestra el otro lado: los pages con respuestas mecánicas son una señal de alarma de deuda técnica. Si el equipo ni los automatiza ni los arregla, el page solo está ocultando el problema.

**El buen monitoreo es aburrido: simple, predecible y de bajo ruido.**

## Lo que me llevo de este capítulo

En **Soluti**, el monitoreo se hacía directamente en la consola de virtualización. Mostraba lo básico, pero no una vista amplia de lo que ocurría. A medida que el entorno creció, implementé **Zabbix** con un módulo de **Puppet**, rastreando CPU, memoria y disco. Eso mejoró la visibilidad sobre los recursos, respaldó la planificación de capacidad y agilizó la actuación antes de una falla mayor, en un entorno que llegó a casi **200 servicios y servidores virtualizados**.

En un gran cliente, ayudé a construir un dashboard de **Zabbix + Grafana** en contenedores, que cubría entornos **AIX, Linux y Windows**, bases de datos IIS, Oracle, SQL Server y DB2, y la caducidad de certificados digitales. El objetivo era una vista en vivo del entorno y actuar antes de que un problema se convirtiera en alerta o ticket. Funcionó: hubo un caso en el que se identificó un problema de Oracle antes de que se activara la cola de soporte.

Pero, mirando a través del lente del capítulo, tenía mucha **white-box** y poca **black-box**. Podía decir cómo estaban la CPU, la memoria y el disco; no podía decir, con la misma claridad, cómo estaba la experiencia del usuario. Mi monitoreo era monitoreo de infraestructura, no monitoreo de servicio en el sentido que usa el libro.

Las cuatro señales doradas me dan el orden que me faltaba: empieza por el síntoma — latencia, tráfico, errores y saturación — y solo después profundiza en la causa. Y recuerda que una alerta no es un correo: si nadie necesita despertarse, no es un page.

**Mi monitoreo miraba a la máquina; el capítulo me enseña a mirar al servicio.**

## Próximos capítulos

En el próximo post, cubriré el **Capítulo 7: La evolución de la automatización en Google**. Es el capítulo que muestra cómo madura la automatización, y por qué la herramienta correcta depende del problema, del equipo y del contexto.

Sigue la serie en [/series/sre/](/es/series/sre/).
