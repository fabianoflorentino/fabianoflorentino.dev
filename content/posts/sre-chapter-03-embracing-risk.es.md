---
date: '2026-11-20T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Abrazar el riesgo'
translationKey: sre_chapter_03_embracing_risk
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-03.png
---

Este es el tercer post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). Después de entender el entorno de producción, el libro introduce ahora una de las ideas más contraintuitivas — y más importantes — de SRE: **por qué el 100% de disponibilidad es el objetivo equivocado**.

## Por qué el 100% no es el objetivo

Al principio suena absurdo. ¿Por qué Google no intentaría construir servicios que nunca fallen?

El capítulo responde con una observación simple: **pasado cierto punto, más confiabilidad empeora un servicio, no lo mejora**. La confiabilidad extrema es cara: limita la velocidad con la que se entregan nuevas funciones, aumenta el costo y reduce la cantidad de funciones que un equipo puede permitirse.

Y hay un punto aún más fuerte: **los usuarios no notan la diferencia**. Alguien con un smartphone que ya es 99% confiable no puede distinguir un servicio 99.99% de uno 99.999%: la experiencia está dominada por componentes menos confiables, como la red celular.

La conclusión es la esencia del capítulo: **SRE no intenta maximizar el uptime, sino equilibrar el riesgo de indisponibilidad con la innovación rápida**. Lo que se optimiza es la felicidad general del usuario: funciones, servicio y rendimiento en conjunto.

## La confiabilidad tiene un costo y no es lineal

El libro hace una afirmación incómoda: **el costo no crece linealmente con la confiabilidad**. Añadir un "nueve" más de disponibilidad puede costar 100 veces más que el incremento anterior.

Ese costo tiene dos dimensiones:

- **Recursos redundantes**: máquinas y equipos adicionales que te permiten bajar sistemas para mantenimiento, o almacenar bloques de paridad para la durabilidad.
- **Costo de oportunidad**: ingenieros dedicados a reducir el riesgo en lugar de construir funciones visibles para el usuario. Cada ingeniero dedicado a la confiabilidad es uno que no está entregando producto nuevo.

SRE trata el riesgo como un **continuo**. El objetivo es hacer un servicio **suficientemente confiable, pero no más confiable de lo que necesita ser**. El objetivo de disponibilidad se convierte, a la vez, en un mínimo y un máximo.

## Medir el riesgo

¿Cómo convertir el "riesgo" en algo medible? El libro se centra en el **tiempo de inactividad no planificado**, expresado en "nueves" de disponibilidad: 99.9%, 99.99%, 99.999%. Cada nueve adicional es un orden de magnitud.

Como referencia: un objetivo del 99.99% permite **52.56 minutos de tiempo de inactividad al año**. La tabla completa está en el [apéndice del libro](https://sre.google/sre-book/availability-table/).

Pero Google rara vez usa una métrica basada en el tiempo. Como los servicios están distribuidos globalmente, estar "parcialmente activo" es la norma. Por eso la disponibilidad se mide mediante la **tasa de éxito de las solicitudes** en una ventana: un servicio que atiende 2.5 millones de solicitudes al día con un objetivo del 99.99% puede fallar hasta 250 solicitudes.

## Cuánto riesgo puede tolerar cada servicio

La tolerancia al riesgo no es un número mágico: depende del servicio. El libro divide el análisis entre servicios de consumo e infraestructura.

Los **servicios de consumo** tienen un equipo de producto que traduce los objetivos de negocio en objetivos concretos. El objetivo de disponibilidad depende de: qué esperan los usuarios, si el servicio está ligado a ingresos, si es de pago o gratuito, y qué ofrecen los competidores. Ejemplos: **Google Apps for Work** apunta al 99.9% (usuarios empresariales que dependen de él para trabajar); **YouTube**, justo después de la adquisición, recibió un objetivo más bajo: en ese momento, la velocidad de evolución importaba más que la estabilidad extrema.

El **tipo de falla** también importa. Una tasa baja y constante de fallas es diferente de una caída total ocasional. El ejemplo del capítulo es impactante: en una app de contactos, que las fotos de perfil no carguen es molesto; **exponer los datos privados de un usuario a otro** es tan grave que se baja todo el servicio durante la investigación.

Y luego está el **costo**. Para Ads, el trade-off es directo: cada solicitud se traduce en ingresos. El libro hace el cálculo: para un servicio de 1 millón de dólares, pasar del 99.9% al 99.99% vale 900 dólares; solo compensa si el costo es menor que eso. Un atajo útil: la tasa de error de fondo de los ISPs se sitúa entre el 0.01% y el 1%; fallar por debajo de eso significa "desaparecer en el ruido".

Los **servicios de infraestructura** son más complicados, porque tienen múltiples clientes con necesidades opuestas. El ejemplo de **Bigtable** es perfecto: quienes sirven datos en la ruta de la solicitud quieren baja latencia y colas vacías; quienes hacen análisis offline quieren throughput y colas nunca vacías. La solución es **dividir el servicio en niveles**: clústeres de baja latencia (caros) y clústeres de throughput (mucho más baratos, a veces entre el 10 y el 50% del costo). En Google+, los datos críticos de privacidad iban a **Spanner** (consistente y global), y los datos opcionales a un almacén de datos más barato. ([Descripciones de Bigtable y Spanner en el capítulo 2](/posts/sre-chapter-02-production-environment/))

La lección general: **expón el costo y deja que los clientes elijan su nivel de servicio**. Las restricciones que parecen incompatibles se resuelven solas cuando cada nivel de servicio tiene un precio explícito.

## Error budget: el riesgo que se convierte en decisión

Esta es la parte más práctica del capítulo. Hay una tensión natural entre el equipo de producto (quiere velocidad) y SRE (quiere confiabilidad). Cada uno ve la mitad del problema y, sin un criterio objetivo, la negociación se convierte en política. El lema no oficial de SRE lo resume: **"la esperanza no es una estrategia"**.

El **error budget** resuelve esto. Así funciona:

1. El equipo de producto define un **SLO**: cuánto uptime debe tener el servicio por trimestre.
2. El monitoreo mide el uptime real, como un tercero neutral.
3. La diferencia entre ambos es el **error budget**: cuánta "falta de confiabilidad" queda en el trimestre.

En la práctica: un SLO del 99.999% da un error budget del 0.001% de fallas. Si un problema causa un 0.0002% de fallas, gastó **el 20% del presupuesto del trimestre**.

La magia es que el error budget **alinea los incentivos**. Mientras quede presupuesto, el equipo puede entregar rápido. Cuando está casi agotado, el propio equipo de producto empieza a pedir más pruebas y menos prisa, porque nadie quiere reventar el presupuesto y frenar el lanzamiento. El equipo se vuelve **autorregulado**. Y si al equipo le cuesta lanzar, puede relajar el SLO — aumentando el presupuesto — para ganar velocidad.

## Lo que me llevo de este capítulo

Lo que más me impactó de este capítulo fue ver que el libro nombra una tensión que viví constantemente, sin tener nunca un criterio claro para resolverla.

En **Soluti**, donde trabajé, la conversación entre desarrollo y operaciones era siempre la misma: **un lado quería entregar, el otro quería estabilizar**, y no había ningún número que lo arbitrase. Fue solo cuando empecé a adoptar **DevOps**, uniendo a los equipos, que entendí que el problema no era la gente, sino la **falta de un objetivo compartido**. El error budget es exactamente eso: un objetivo que ambos lados aceptan, sacando la decisión de la política.

La idea de "suficientemente confiable" también cambió cómo veía un proyecto. En un gran minorista brasileño, **producción y desarrollo compartían el mismo clúster de Kubernetes**, lo que significaba que el negocio asumía un riesgo que nadie había cuantificado. Separarlos en clústeres dedicados no fue solo una mejora técnica: fue **alinear el riesgo aceptado con la tolerancia real del negocio**. Producción obtuvo alta disponibilidad, y desarrollo ganó la libertad de fallar sin tumbar al cliente.

Y el costo de oportunidad es, para mí, la parte más honesta. Cada hora que pasé entregando servidores a mano o apagando incendios fue tiempo **no invertido** en mejorar el entorno. Cuando automatizé con Puppet y Ansible — de **días a minutos**, con la cola de tickets cayendo **más de un 60%** — lo que gané no fue solo velocidad: fue devolverle ese tiempo a la ingeniería de verdad.

Al final, la idea que me queda es esta: **la confiabilidad no es un fin en sí misma**. Es una moneda que intercambias por velocidad, costo y funciones. Quienes tratan la disponibilidad como dogma pagan caro; quienes la tratan como un presupuesto toman decisiones conscientes.

## Próximos capítulos

En el próximo post, cubriré el **Capítulo 4: Objetivos de nivel de servicio (Service Level Objectives)**. Es ahí donde el libro formaliza lo que el error budget asume: cómo definir SLOs, SLIs y SLAs, y por qué elegir los indicadores correctos es la mitad del trabajo.

Sigue la serie en [/series/sre/](/series/sre/).
