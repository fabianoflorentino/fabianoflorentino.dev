---
date: '2026-12-04T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Simplicidad'
translationKey: sre_chapter_09_simplicity
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-09.png
---

Este es el noveno post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). Después de cubrir la ingeniería de release, el [capítulo 9](https://sre.google/sre-book/simplicity/) abre con una frase que lo resume todo: **el precio de la confiabilidad es la búsqueda de la máxima simplicidad** (C.A.R. Hoare). Es el capítulo que defiende lo "aburrido" como una virtud.

## Estabilidad frente a agilidad

El software es inherentemente dinámico e inestable —solo podría ser perfectamente estable en el vacío—. Si dejamos de cambiar el código, dejamos de introducir bugs; si congelamos la base de usuarios, no necesitamos escalar. Como lo plantea el capítulo, **el trabajo de un SRE es mantener en equilibrio la agilidad y la estabilidad**.

A veces vale la pena sacrificar estabilidad por agilidad. Ese es el caso del *código exploratorio*: escribir código con fecha de caducidad, sabiendo que el primer intento existe para entender el problema y luego desecharlo. El código con fecha de vencimiento puede ser más flexible con las pruebas, porque nunca llegará a producción.

Pero para la mayoría de los sistemas, lo que queremos es equilibrio. Y la experiencia de Google muestra un resultado contraintuitivo: **los procesos confiables en realidad aumentan la agilidad**. Los rollouts rápidos y confiables hacen que los cambios sean más fáciles de observar —un bug que aparece tarda menos en encontrarse y corregirse—.

**La confiabilidad y la agilidad no son opuestas; bien hechas, una alimenta a la otra.**

## La virtud de lo aburrido

A diferencia de casi todo lo demás en la vida, "aburrido" es un elogio en software. No queremos programas espontáneos e interesantes; queremos que sigan el guion y cumplan su objetivo de forma predecible. **Las sorpresas en producción son la némesis del SRE.**

Fred Brooks, en su ensayo "No Silver Bullet", separa la complejidad esencial de la complejidad accidental. La complejidad esencial es inherente al problema y no se puede eliminar. La complejidad accidental viene de decisiones de ingeniería y sí se puede eliminar —como escribir un servidor web en Java y tener que lidiar con el impacto de la recolección de basura—.

Para minimizar la complejidad accidental, los SRE deben oponerse cuando se introduce complejidad accidental en sus sistemas, y eliminar constantemente la complejidad en los sistemas que asumen.

**Aceptas la complejidad esencial; persigues y eliminas la accidental.**

## Cada línea nueva es un pasivo

Los ingenieros se encariñan con su propio código. "¿Y si lo necesitamos después?", "¿Por qué no simplemente comentar el código?" o "¿Por qué no esconderlo detrás de un flag?". El capítulo es contundente: todas son ideas terribles. El código comentado se convierte en una distracción; el código muerto escondido detrás de un flag siempre apagado es una bomba de tiempo —como en el caso de [Knight Capital](https://www.sec.gov/newsroom/press-releases/2013-222)—.

Para un servicio que debe estar disponible 24/7, **cada línea nueva de código es un pasivo**. Por eso SRE promueve: asegurar que todo el código tenga un propósito esencial, eliminar el código muerto de forma rutinaria e incorporar la detección de código inflado en las pruebas.

De ahí la métrica de "líneas negativas": un proyecto más pequeño es más fácil de entender, más fácil de probar y a menudo tiene menos defectos. El capítulo incluso bromea con que parte del código más satisfactorio fue eliminar miles de líneas que ya no servían.

**El código que no escribes es el bug que no existe.**

*Lectura adicional: la [orden de la SEC](https://www.sec.gov/litigation/admin/2013/34-70694.pdf) detalla el código descontinuado que quedó en el sistema (Power Peg) y la pérdida de 460 millones de dólares en 45 minutos; véase también el artículo de [Wikipedia](https://en.wikipedia.org/wiki/Knight_Capital_Group).*

## APIs mínimas y modularidad

Antoine de Saint-Exupéry escribió que la perfección se alcanza no cuando no queda nada por añadir, sino cuando no queda nada por quitar. Para las APIs, esto es literal: **menos métodos y menos argumentos hacen una API más fácil de entender** —y el esfuerzo restante se invierte en hacer excelentes los métodos existentes—.

La misma lógica se aplica a los sistemas distribuidos: el acoplamiento débil entre binarios (y entre binarios y configuración) promueve agilidad y estabilidad al mismo tiempo. Un bug en un componente se puede corregir y enviar sin tocar el resto. Versionar las APIs permite que cada parte evolucione a su propio ritmo, en lugar de forzar un push completo con cada feature.

El capítulo también menciona los **protocol buffers** de Google, creados precisamente para ser compatibles hacia atrás y hacia adelante —modularidad aplicada al formato de datos—.

**Menos superficie, más enfoque: lo que no expones, no tienes que mantenerlo.**

## Simplicidad en el release

Los releases simples suelen ser mejores que los complicados. Es mucho más fácil medir el impacto de un solo cambio que de cien cambios a la vez. Si el rendimiento se degrada después de un lote de cien cambios, averiguar cuál causó el problema exige mucho más trabajo.

La comparación del capítulo es con el descenso de gradiente en machine learning: **dar pasos pequeños y comprobar si cada paso mejora o empeora**. Con releases más pequeños, avanzamos más rápido y con más confianza, porque cada cambio se entiende de forma aislada.

**Releases en lotes pequeños: cada paso se entiende, y la confianza crece con él.**

## Qué me llevo de este capítulo

En un gran minorista brasileño, vi de cerca el costo de la complejidad accidental. Producción y desarrollo compartían el mismo clúster de Kubernetes. En teoría, parecía eficiente: un solo lugar que cuidar. En la práctica, los dos entornos peleaban por la misma CPU, memoria y disco —y producción pagaba el precio, con incidentes reactivos y degradación del rendimiento—.

La solución no fue sofisticada; fue simple: **separar**. Creamos un clúster de producción dedicado (vCenter, máquinas virtuales y automatización con Ansible/Kubespray), dejando desarrollo en su propio clúster. A partir de ahí, cada entorno tuvo recursos dedicados, y un cambio en uno dejó de afectar al otro.

Mirándolo con la lente del capítulo, fue lo "aburrido" venciendo a lo "listo". Compartirlo todo era complejidad accidental; aislar los entornos eliminó esa complejidad y restauró la disponibilidad. Y, como dice el libro, eliminar complejidad no fue menos innovación —fue más espacio para ella—.

**La simplicidad no es hacer menos; es quitar lo que no necesitaba estar ahí.**

## Próximos capítulos

En el próximo post, hablaré del **Capítulo 10: Alertas prácticas**. Es el capítulo sobre cuándo una alerta debería —y no debería— despertar a una persona.

Sigue la serie en [/series/sre/](/es/series/sre/).
