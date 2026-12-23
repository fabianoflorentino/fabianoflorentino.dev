---
date: '2026-12-22T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Gestión de incidentes'
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-14.png
---

Este es el decimocuarto post de la serie sobre el libro [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). El [capítulo 14](https://sre.google/sre-book/managing-incidents/) trata de cómo gestionar un incidente — y de por qué la estructura de mando, más que el talento técnico, decide si la respuesta contiene o amplifica el daño.

## El incidente desgobernado

El capítulo abre con Mary, la ingeniera de guardia a las 2 de la tarde de un jueves. El pager dispara: un datacenter dejó de servir tráfico. Minutos después cae el segundo — y pronto el tercero de cinco. El rollback no funciona; la ingeniera que escribió el código es despertada a las 3:30; los colegas empiezan a "solo mirar"; los ejecutivos exigen un ETA y sugieren cosas como "aumenta el tamaño de página". En medio del caos, alguien hace un cambio por su cuenta que tumba lo que quedaba.

Nadie actuaba de mala fe — todos hacían lo que creían que era su trabajo. Lo que faltaba era **estructura**, y el capítulo señala tres peligros:

- **Foco técnico agudo**: la persona de guardia estaba tan metida en la corrección que perdió la visión de conjunto.
- **Mala comunicación**: nadie sabía qué estaba haciendo el colega.
- ***Freelancing***: cambios hechos en paralelo, sin coordinación, que empeoran el incidente.

**Un incidente desgobernado no es falta de competencia — es falta de estructura.**

## Roles que dan autonomía

La gestión de incidentes de Google se basa en el **Incident Command System (ICS)**, un modelo de mando de emergencias conocido por su claridad y escalabilidad. El principio central es la **separación recursiva de responsabilidades** en roles distintos:

- **Mando**: el *incident commander* guarda el estado de alto nivel y estructura la fuerza de trabajo, delegando según la prioridad.
- **Operación**: el *Ops lead* aplica las herramientas operativas — y es el único grupo autorizado a tocar el sistema durante el incidente.
- **Comunicación**: la cara pública, responsable de actualizar al equipo y a las partes interesadas.
- **Planificación**: se ocupa del largo plazo — abrir bugs, organizar handoffs, rastrear lo que se desvió de lo normal.

Lo contraintuitivo es que separar roles **da más autonomía**, no menos. Cada uno actúa dentro de su alcance sin tener que adivinar qué hace el otro.

**Un rol claro es lo que libera — no lo que encasilla.**

## Puesto de mando y documento vivo

Los interesados necesitan saber **dónde** interactuar con el comandante. A veces eso se convierte en una *war room* física; otras veces cada uno trabaja en su escritorio, siguiendo un canal central — en Google, el **IRC**, que además funciona como registro de la comunicación del incidente.

La responsabilidad más importante del comandante es mantener un **documento vivo de estado del incidente**, editable por varias personas a la vez. Puede ser desordenado, pero debe ser funcional — con la información más importante arriba. Ese documento se guarda para el postmortem.

Y el mando necesita un **handoff claro**: en el cambio de turno, el nuevo comandante solo asume tras un reconocimiento explícito — "ahora eres el comandante del incidente, ¿ok?".

**El mando debe ser visible, y el estado debe estar escrito.**

## Cuándo declarar un incidente

Mejor declarar temprano y cerrar simple que montar la estructura horas después de que el problema creció. El capítulo da tres preguntas para decidir:

- ¿Necesitas involucrar a un segundo equipo?
- ¿El outage es visible para el cliente?
- ¿El problema sigue sin resolverse tras una hora de análisis concentrado?

Si cualquiera es verdad, es un incidente. Y la competencia **se atrofia** cuando no se usa — por eso el framework debe ejercitarse en los cambios del día a día y en las pruebas de disaster recovery.

**Declarar temprano y cerrar simple es mejor que declarar tarde y correr.**

## El músculo del mando

El capítulo cierra con prácticas breves: **prioriza** (detén la hemorragia, restaura el servicio, preserva las evidencias), **prepárate** (documenta el proceso de antemano), **confía** (autonomía total dentro del rol), **obsérvate** (si llega el pánico, pide refuerzo), **reconsidera** (evalúa si el camino actual sigue teniendo sentido) y **practica** (usa el proceso hasta que sea hábito).

Y la última: **cambia de rol**. ¿Fuiste comandante la última vez? Esta vez sé operación o comunicación. Todos deben conocer cada función.

**El mando de incidentes es un músculo — sin práctica, se atrofia.**

## Lo que me llevo de este capítulo

En catorce años de operación, respondí a incidentes y gestioné colas de tickets — pero nunca monté una estructura de mando. En una consultoría de monitoreo, reduje la cola en más del 60% y dejé el backlog de entregas en cero. Eso era **gestión de cola, no gestión de incidentes**: no había comandante, roles separados, documento vivo ni handoff explícito. En la crisis, todos "solo mirando" el mismo terminal — el retrato exacto del incidente desgobernado que abre el capítulo.

Lo que más reconocí fue el *freelancing*: el cambio hecho en paralelo, con la mejor de las intenciones, que empeora todo. Lo he visto pasar, y el capítulo acierta el diagnóstico — el problema no es la persona, es la ausencia de roles claros.

Lo que todavía no tuve es la disciplina que el capítulo estructura: las tres preguntas para declarar el incidente, los cuatro roles, el documento vivo. Es lo que estudio para aplicar — y sigo practicando escenarios de respuesta en herramientas que desarrollo, para entrenar el mando antes de necesitarlo de verdad.

**Reducir la cola lo hice; comandar el incidente es el siguiente paso.**

## Próximos capítulos

En el próximo post hablaré del **Capítulo 15: Cultura de postmortem** (_Postmortem Culture: Learning from Failure_). Ahí es donde el incidente se vuelve aprendizaje — y el error deja de ser motivo de culpa para convertirse en fuente de mejora.

Sigue la serie en [/series/sre/](/series/sre/).
