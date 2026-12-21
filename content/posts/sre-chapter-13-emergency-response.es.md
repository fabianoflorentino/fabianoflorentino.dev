---
date: '2026-12-21T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Respuesta a emergencias'
translationKey: sre_chapter_13_emergency_response
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-13.png
---

Este es el decimotercer post de la serie sobre el libro [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). El [capítulo 13](https://sre.google/sre-book/emergency-response/) trata de qué hacer cuando el sistema se rompe de verdad — y de por qué la respuesta, más que el problema, define la salud de una operación.

## No entres en pánico

Una emergencia es el momento en que el sistema se sale del carril y alguien tiene que actuar ya. El capítulo abre con la instrucción más simple y más difícil de cumplir: **no entres en pánico**. Nadie está en peligro físico — solo unos pobres electrones están en apuros. Respira hondo y sigue el proceso.

Si la presión aprieta, **suma más gente**. En el peor de los casos, se pagina a toda la empresa. Nadie nace respondiendo bien a una emergencia: una respuesta decente viene de la **preparación y el entrenamiento** — periódicos, pertinentes y prácticos, con el apoyo de la gerencia para gastar tiempo, energía e incluso disponibilidad en eso.

**A una emergencia se responde con proceso, no con reflejo.**

## Los tres desencadenantes

El capítulo cuenta tres incidentes reales, cada uno con un origen distinto:

- **Emergencia inducida por un test**: un test bloqueó el acceso a una base de datos MySQL — una entre un centenar — y expuso dependencias ocultas que tumbaron servicios internos y externos en cuestión de minutos.
- **Emergencia inducida por un cambio**: un cambio de configuración empujado globalmente un viernes provocó un **crash-loop** en prácticamente toda la flota, tumbando sistemas internos y externos a la vez.
- **Emergencia inducida por un proceso**: un bug en la automatización de desmantelamiento mandó máquinas de todo el mundo a la cola de **Diskerase** — la que borra los discos.

Tres orígenes distintos, pero el capítulo no se detiene en el desencadenante. Lo que analiza es la **respuesta**.

**El desencadenante cambia; la disciplina de la respuesta, no.**

## La persona con más contexto

En los tres casos, la resolución no vino de un héroe solitario. Vino de **lanzar la red más lejos**: sumar más gente, buscar ayuda, hacer lo que haga falta — y rápido.

El capítulo señala un detalle contraintuitivo: la persona con más estado sobre el incidente suele ser **la que lo desencadenó**. En el caso del cambio global, fue el propio ingeniero del push quien, siguiendo los canales en tiempo real, revirtió el cambio en cinco minutos. Fue suerte — no tenía por qué estar ahí —, pero la lección queda: **usa a quien tiene más contexto, aunque haya sido quien pulsó el botón**.

**En una emergencia, el mejor recurso es quien tiene más contexto — no el héroe más rápido.**

## Rollback y monitoreo son parte de la respuesta

La emergencia inducida por el test enseñó una lección cara: los **procedimientos de rollback no se habían probado** en un entorno de pruebas y, por eso, fallaron y alargaron el outage. El test en sí funcionó — reveló dependencias ocultas —, pero el camino de vuelta no estaba ensayado.

El otro caso mostró el **monitoreo en sus dos caras**: detectó el problema en segundos, pero también disparó alertas en masa, abrumando a los de guardia y entorpeciendo la propia comunicación. Un buen monitoreo no es el que grita más — es el que **apunta con precisión**.

**Probar el rollback es tan importante como probar el cambio.**

## Aprende del pasado, prueba el futuro

Después de mitigar, el capítulo insiste: **documenta**. Mantener el historial de outages — postmortems publicados y organizados — es lo que impide que el mismo outage vuelva a ocurrir, con casi los mismos desencadenantes.

Y están las preguntas grandes: ¿qué pasa si se corta la luz? ¿Si el datacenter principal se queda a oscuras? ¿Si alguien compromete el servidor web? ¿A quién llamas? ¿Quién firma el cheque? La respuesta del capítulo es el **testeo proactivo**: prefiere romper el sistema a las dos de la tarde, con todo el equipo cerca, a romperlo a las dos de la mañana de un sábado.

**Mejor romperlo a propósito que ser tomado por sorpresa.**

## Lo que me llevo de este capítulo

En catorce años de operación, respondí a emergencias de la forma en que la mayoría lo hace: **de manera reactiva, apoyado en el conocimiento individual**. Nunca hubo un proceso formal de respuesta, roles definidos ni un historial estructurado de qué se rompió y por qué. El capítulo me muestra lo que no tenía — y confirma algo que sentía en los huesos.

El paralelo más honesto es el de "lanzar la red más lejos". En la plataforma de salud que ayudé a estabilizar, la investigación solo avanzó cuando reunimos **operación, red, base de datos, aplicación y cuentas** — gente que cargaba un pedazo del contexto. La solución no estaba en un único cerebro, y eso es exactamente lo que enseña el capítulo.

Lo que todavía no tengo es el resto: rollback ensayado, historial de outages publicado y el hábito de romper el sistema a propósito antes de que se rompa solo. Es la disciplina que estudio para aplicar en el futuro — y, para eso, sigo desarrollando herramientas para practicar la respuesta a emergencias en un entorno controlado, en lugar de esperar un incidente real para aprender.

**Sabía apagar el incendio; este capítulo me enseña a entrenar antes de que empiece.**

## Próximos capítulos

En el próximo post, hablaré del **Capítulo 14: Gestión de incidentes** (_Managing Incidents_). Ahí es donde la respuesta gana mando, roles y una línea clara de autoridad.

Sigue la serie en [/series/sre/](/series/sre/).
