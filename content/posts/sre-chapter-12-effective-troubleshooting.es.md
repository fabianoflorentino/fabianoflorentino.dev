---
date: '2026-12-16T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Troubleshooting eficaz'
translationKey: sre_chapter_12_effective_troubleshooting
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-12.png
---

Este es el duodécimo post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). El [capítulo 12](https://sre.google/sre-book/effective-troubleshooting/) trata sobre la habilidad más subestimada en operaciones: el **troubleshooting eficaz**. Si el capítulo 11 era sobre quién responde el page, este es sobre qué pasa una vez que empieza la investigación —y por qué el método vence al instinto—.

## Método, no un don

El troubleshooting suele tratarse como un talento innato: lo tienes o no lo tienes. El capítulo no está de acuerdo. Es **aprendible y enseñable** —solo parece magia porque quienes lo hacen desde hace años han internalizado el proceso, como alguien que aprendió a andar en bicicleta y ya no puede explicar cómo—.

Formalmente, el proceso es el **método hipotético-deductivo**: a partir de las observaciones del sistema y de la comprensión de cómo debería funcionar, formulas hipótesis sobre la causa y las pones a prueba, iterando hasta encontrar la causa raíz. Hay dos formas de probar: comparar el estado observado con tu teoría, o **tratar** activamente el sistema de forma controlada y observar el resultado.

**El troubleshooting no es un don; es el método científico aplicado a un sistema roto.**

## Las trampas clásicas

Si el método es simple, lo que se interpone es el razonamiento. El capítulo enumera las trampas clásicas:

- **Mirar el síntoma equivocado**: perseguir una métrica irrelevante en una búsqueda infructuosa.
- **Culpar al pasado**: asumir que, como falló una vez por una razón, debe ser la misma razón otra vez.
- **Correlación espuria**: confundir coincidencia con causa. Correlación no es causalidad.

La regla de los médicos se aplica al SRE: **cuando oyes cascos, piensa en caballos, no en cebras**. Y, en igualdad de condiciones, prefiere la explicación más simple.

**Antes de perseguir la causa rara, descarta la común.**

## Primero, detén la hemorragia

Todo problema empieza con un **reporte**: el comportamiento esperado, el comportamiento real y, si es posible, cómo reproducirlo. En Google, cada issue se convierte en un bug —incluso los que llegan por chat— para crear un registro buscable de la investigación.

Pero el primer instinto —buscar la causa raíz lo más rápido posible— es el equivocado. La prioridad es **hacer que el sistema funcione lo mejor posible dadas las circunstancias**: desviar tráfico, deshabilitar subsistemas, aligerar la carga. A los pilotos novatos se les enseña: **primero, vuela el avión**.

**Detener la hemorragia viene antes de encontrar al culpable.**

## Examinar y diagnosticar

Para investigar, necesitas ver qué está haciendo cada componente. Tres herramientas: **métricas** (series temporales para encontrar dónde empezó el problema), **logs** (qué estaba haciendo el proceso en un momento dado) y **estado actual** (endpoints que exponen llamadas, tasas de error y latencia).

Con visibilidad, el diagnóstico sigue tres técnicas genéricas: **simplificar y reducir** (divide y vencerás, o dividir en dos), **preguntar qué, dónde y por qué** (los "cinco porqués"), y **qué lo tocó por última vez** (un sistema en movimiento tiende a seguir en movimiento —hasta que alguien cambia algo—).

El caso de estudio del capítulo es ejemplar: **App Engine** —la plataforma como servicio de Google Cloud— se puso lento, y la teoría del indexado parecía obvia, hasta que el tracing mostró que incluso el contenido estático era lento. La correlación era **espuria**. La causa real: un escáner de seguridad creó miles de objetos de lista blanca que la app empezó a verificar en cada request.

**La causa obvia es la primera que se descarta.**

## Los resultados negativos son magia

Probar hipótesis es, en la práctica, descartar las equivocadas. Un **resultado negativo** —el experimento que no funcionó como se esperaba— no es un fracaso: es una certeza. Te dice lo que el sistema **no** es, y eso es oro para quien venga después.

Por eso el capítulo insiste: **publica tus resultados negativos**. Los microbenchmarks, los antipatrones documentados y los postmortems que dicen "probamos X y no funcionó" aceleran a toda la industria. Un documento de diseño que nunca menciona el fracaso está sobreexpurgado o no se escribió con rigor.

**Aprender lo que no funciona también es progreso.**

## Qué me llevo de este capítulo

El troubleshooting, para mí, siempre fue la parte más artesanal de las operaciones: se sentía como instinto, no como método. El capítulo me mostró que el instinto, en el fondo, es método internalizado —y que puede escribirse—.

El caso que más resuena con este capítulo es la plataforma de salud que ayudé a estabilizar. Participé en una **investigación interfuncional** —operaciones, redes, DBA, aplicación y cuentas— para restaurar la estabilidad de una plataforma que atendía a unos **13 millones de beneficiarios**, bajo **HIPAA** y restricciones presupuestarias.

El capítulo advierte que la correlación no es causalidad, y que los sistemas reales suelen tener varias causas apiladas, no una sola. Eso es exactamente lo que el equipo encontró allí: no había un culpable, había tres. Un proceso legado con una **fuga de memoria**; **TCP keepalive** configurado en el balanceador de carga; y código de desarrollo sobrante que llamaba a un servicio local inexistente, causando **timeouts de 2.4 segundos**. El hallazgo solo fue posible gracias al **monitoreo que desplegué junto con el equipo** —la vista en vivo que la investigación necesitaba—.

Eliminar las tres, una a la vez, fue el "simplificar y reducir" del capítulo en la práctica: dividir el problema y atacar cada causa por separado. El resultado llegó en números —tasa de error de **43.6% a 0.2%** y éxito de transacciones de **55.45% a 99.5%**, con **2,900 llamadas por minuto** y **181 ms** de tiempo de respuesta promedio—.

El capítulo me dio el vocabulario para algo que solía hacer por instinto —el método hipotético-deductivo, "primero detén la hemorragia" y la honestidad de registrar lo que no funcionó—. Lo que aún me falta es la disciplina de un **postmortem sin culpas** documentado. Ese es el siguiente paso, y sigo desarrollando herramientas para aplicar el conocimiento y mantener el concepto claro hasta llegar allí.

**Trataba el troubleshooting como instinto; el capítulo me muestra que el instinto es método aún no escrito.**

## Próximos capítulos

En el próximo post, hablaré del **Capítulo 13: Respuesta ante emergencias**. Es ahí donde un incidente gana comando, roles y disciplina.

Sigue la serie en [/series/sre/](/es/series/sre/).
