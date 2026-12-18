---
date: '2026-11-23T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Eliminar el toil'
translationKey: sre_chapter_05_eliminating_toil
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-05.png
---

Este es el quinto post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). Después de cubrir los SLOs, el libro se centra en el trabajo que consume el tiempo de un SRE. El [Capítulo 5](https://sre.google/sre-book/eliminating-toil/) abre con una frase de Carla Geisser que vale todo el post: **"Si un operador humano necesita tocar tu sistema durante las operaciones normales, tienes un bug. La definición de 'normal' cambia a medida que tus sistemas crecen."**

## Qué es el toil, y qué no es

*Toil* no es simplemente "trabajo que no me gusta hacer". La preferencia personal no lo define: algunos incluso disfrutan de tareas manuales y repetitivas. Tampoco es cualquier tarea administrativa. El libro separa tres cosas:

- **Overhead (gastos generales)**: trabajo administrativo no vinculado directamente a operar un servicio: reuniones, fijación de objetivos, papeleo de RR. HH., snippets semanales.
- **Trabajo pesado con valor duradero**: limpiar una configuración de alertas desordenada puede ser tedioso, pero deja el servicio mejor. Eso no es toil.
- **Toil**: trabajo vinculado a operar un servicio que tiende a ser **manual, repetitivo, automatizable, táctico, sin valor duradero y lineal con el crecimiento del servicio**.

Una tarea no necesita cumplir todos los criterios para ser toil. Cuanto más se acerque a esa lista, más probable es que lo sea. Un detalle importante: ejecutar un script manualmente sigue siendo toil: el tiempo de intervención humana cuenta, incluso si el script hace el trabajo pesado. Y si una tarea requiere juicio humano, ten cuidado: el problema real puede ser un sistema mal diseñado que exige juicio humano varias veces al día.

**El toil no es el trabajo aburrido; es el trabajo que no deja el sistema mejor una vez que terminas.**

## Por qué menos toil es mejor

El objetivo público de Google SRE es mantener el toil **por debajo del 50% del tiempo de cada SRE**. Al menos la otra mitad debería ir a trabajo de ingeniería que reduzca el toil futuro o añada funciones al servicio.

La razón es simple: **el toil se expande si nadie pone un límite**. Sin un objetivo explícito, llena el 100% del tiempo de todos y la organización se convierte en operaciones. El trabajo de reducir el toil y escalar los servicios es exactamente la "Ingeniería" de *Site Reliability Engineering*.

El capítulo hace las cuentas del on-call. En una rotación de 6 personas con una semana de on-call primario y una de on-call secundario, al menos 2 de cada 6 semanas van a on-call e interrupciones: **el 33% del tiempo**. En una rotación de 8 personas, el mínimo baja al **25%**. En las encuestas trimestrales de Google, el promedio se sitúa en torno al **33%**, por debajo del objetivo del 50%, pero con valores atípicos: algunos SREs reportan 0% y otros 80%. Cuando una sola persona carga con demasiado toil, es señal de que la carga necesita redistribuirse.

**No se combate el toil con buenas intenciones; se combate con límites, medición e ingeniería.**

## Qué cuenta como ingeniería

El capítulo también traza el otro lado: **el trabajo de ingeniería es novedoso, requiere juicio humano, produce una mejora permanente y está guiado por la estrategia**. Cuanto más generalizable sea la solución, mejor: ayuda al equipo a operar más servicios con la misma plantilla.

Las actividades de un SRE se dividen aproximadamente en cuatro casillas:

- **Ingeniería de software**: escribir o modificar código, construir herramientas y frameworks, añadir funciones de escalabilidad y confiabilidad, mejorar la infraestructura como código.
- **Ingeniería de sistemas**: configurar sistemas de producción, ajustar parámetros, documentar de forma que un esfuerzo puntual se convierta en mejora duradera; incluye monitoreo, balanceo de carga, configuración de servidores y consultoría de arquitectura.
- **Toil**: trabajo manual y repetitivo vinculado directamente a operar el servicio.
- **Overhead**: trabajo administrativo no vinculado directamente al servicio.

El objetivo del 50% es un promedio a lo largo de unos trimestres o un año, no una cuota diaria. El toil es irregular: algunas semanas concentran más apagado de incendios, y un equipo puede caer temporalmente por debajo del mínimo del 50% de ingeniería. El problema es cuando el **tiempo de ingeniería** se mantiene persistentemente por debajo del 50% — lo que significa que el toil supera el 50% —, porque ese es el momento de parar y averiguar qué va mal.

**Si todo tu tiempo se va en apagar incendios, no estás escalando el servicio; solo estás pagando su factura.**

## El toil no siempre es el villano

El libro es honesto: **el toil en pequeñas dosis no es necesariamente malo**. Las tareas predecibles y repetitivas pueden ser tranquilizadoras, dar victorias rápidas y conllevar bajo riesgo. Todo el mundo necesita un poco de eso de vez en cuando.

El problema es la cantidad. Demasiado toil provoca **estancamiento profesional** y **baja moral**: burnout, aburrimiento, descontento. Y el efecto no es solo individual:

- **Crea confusión**: si los equipos de SRE hacen demasiado toil, se vuelve menos claro que SRE es una organización de ingeniería.
- **Frena el progreso**: el tiempo dedicado al trabajo manual es tiempo no dedicado a entregar funciones.
- **Sienta precedente**: quienes aceptan el toil en silencio atraen aún más toil, incluido trabajo que debería pertenecer a los equipos de desarrollo.
- **Aumenta la rotación**: los mejores ingenieros buscan trabajo más gratificante.
- **Rompe la confianza**: las personas que se unen a SRE esperando trabajo de proyectos se sienten engañadas.

**El toil aceptable es una dosis; el toil crónico es cultura, y la cultura se arregla con ingeniería y límites.**

## Qué hacer con el toil

El capítulo no vende una bala de plata. El camino es **medir, clasificar y atacar**:

1. **Mide** cuánto tiempo se va al toil, separándolo del overhead y de la ingeniería.
2. **Clasifica** qué es manual, repetitivo, automatizable, táctico, sin valor duradero y lineal con el crecimiento.
3. **Elimina, automatiza o rediseña**: a veces la mejor automatización es eliminar la necesidad de la tarea.

La frase de Carla Geisser vuelve aquí: si un humano tiene que tocar el sistema durante las operaciones normales, eso es un bug. El "normal" de hoy no será el "normal" de mañana, porque el sistema crece. La disciplina es **eliminar un poco de toil cada semana** con ingeniería real, en lugar de esperar el gran proyecto de automatización que nunca arranca.

**La automatización no es el objetivo; es el medio para devolver el tiempo humano a lo que no escala por sí solo.**

## Lo que me llevo de este capítulo

Durante mucho tiempo, llamé al toil "rutina".

En **Soluti**, el aprovisionamiento de servidores seguía los requisitos de cumplimiento del regulador y se hacía a mano. Cada entorno tardaba **días** en entregarse. Cuando la infraestructura creció de poco más de **20 servidores a 100 y luego 150**, se hizo evidente que la rutina no escalaría. Con **Puppet**, el proceso se convirtió en código y el tiempo de entrega bajó de días a **minutos**, incluidas las comprobaciones de cumplimiento y seguridad que antes dependían de una lista de verificación manual.

En **2Com Consulting**, el problema era la entrega del monitoreo: configuración manual, sin proceso, sin documentación, que tardaba **días** en llegar al cliente. Con **OMD + Ansible**, el tiempo de entrega bajó a **30–40 minutos** (dependiendo del internet del cliente), la cola de tickets se redujo **más del 60%** y la cola de entregas se **eliminó por completo**, atendiendo a una base de unos **700 clientes**. Puppet se probó primero, pero su modelo servidor-agente y su curva de aprendizaje jugaron en su contra; Ansible ganó por ser sin agente, declarativo y por usar SSH/WinRM.

Lo que no estaba haciendo — y el capítulo lo deja claro — era **medir el toil**. Sin porcentaje, sin presupuesto del 50%, sin separación entre toil y overhead. La automatización surgió de la presión del crecimiento y de la cola, no de un diagnóstico formal. **Yo trataba el síntoma; el capítulo me da el criterio.**

Hoy lo vería de otra forma: medir qué se repite, cuánto tiempo consume y qué crece con el servicio. Porque el toil no es solo "trabajo manual": es el trabajo que **escala con el servicio** y devuelve al equipo al mismo lugar. Automatizar lo que se repite es lo que convierte las operaciones en ingeniería.

## Próximos capítulos

En el próximo post, cubriré el **Capítulo 6: Monitoreo de sistemas distribuidos**. Es el capítulo que conecta las señales que medimos con la pregunta que importa: ¿qué merece despertar a alguien a las 3 de la mañana?

Sigue la serie en [/series/sre/](/series/sre/).
