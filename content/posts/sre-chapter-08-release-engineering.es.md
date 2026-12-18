---
date: '2026-11-30T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Ingeniería de release en Google'
translationKey: sre_chapter_08_release_engineering
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-08.png
---

Este es el octavo post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). En el capítulo anterior vimos la automatización como un multiplicador de fuerza. Ahora el [capítulo 8](https://sre.google/sre-book/release-engineering/) aplica esa idea a poner software en producción: la **ingeniería de release** es la disciplina de construir y entregar software de forma repetible —sin "copos de nieve únicos"—.

## El rol de un Release Engineer

Un Release Engineer necesita entender, de extremo a extremo, el camino del código a producción: control de versiones, compiladores, configuración de build, herramientas de empaquetado e instaladores. No es solo "la persona que hace el deploy"; define **cómo** el software sale del repositorio y se convierte en un binario ejecutable.

En Google, el rol se basa en datos: las herramientas miden la **velocidad de release** —cuánto tarda un cambio de código en llegar a producción— y qué features se usan en los archivos de build. Existen buenas prácticas (flags de compilador, formatos de build ID, pasos obligatorios) para que cualquier equipo pueda hacer release con un método consistente y repetible.

Los Release Engineers trabajan junto a los SRE para definir **canarying, despliegues ininterrumpidos y rollback**. El objetivo es que nadie tenga que reinventar la rueda —mal— en el momento del release.

**Los releases confiables empiezan con un proceso confiable: del código fuente al despliegue.**

## La filosofía: cuatro principios

El capítulo resume la ingeniería de release de Google en cuatro principios:

- **Autoservicio**: los equipos deben ser autosuficientes. Con miles de ingenieros y productos, la alta velocidad solo ocurre porque cada equipo decide cuándo y cómo hacer release —con un proceso automatizado hasta el punto de requerir muy poca intervención humana—.
- **Alta velocidad**: los releases frecuentes implican menos cambios entre versiones, lo que facilita las pruebas y la depuración. Algunos equipos compilan cada hora; otros adoptan **"push on green"**, enviando cada build que pasa sus pruebas.
- **Builds herméticos**: dos personas que compilan la misma revisión en máquinas distintas deben obtener resultados idénticos. El build no depende de librerías instaladas en la máquina ni de servicios externos; las dependencias y los compiladores tienen versiones conocidas y versionadas.
- **Aplicación de políticas**: las capas de seguridad y control de acceso definen quién puede aprobar cambios, crear un release, aprobar cherry picks o cambiar una configuración de build. Casi todos los cambios pasan por revisión de código, y el sistema genera un informe de todo lo que hay en el release.

El concepto de **build hermético** es el corazón de esto: si no puedes reconstruir el binario exacto que está corriendo, corregir un bug de producción se convierte en una lotería. Google lo resuelve recompilando en la misma revisión y aplicando cambios puntuales mediante **cherry pick**.

**Un release no es una acción; es un artefacto reproducible y auditable.**

## El pipeline: Blaze, Rapid y MPM

El sistema de release de Google se llama **Rapid**. Combina varias tecnologías internas para entregar releases escalables, herméticos y confiables.

- **[Blaze](https://sre.google/sre-book/release-engineering/#building-lqsAI1uM)** es la herramienta de build (publicada en código abierto como **Bazel**). Soporta C++, Java, Python, Go y JavaScript, definiendo targets y dependencias. Cada binario lleva una fecha de build, una revisión y un identificador —para poder rastrear exactamente cómo se produjo—.
- **Branching**: casi nada se envía directamente desde la rama principal. Un release sale de una rama en una revisión específica; las correcciones van a la rama principal y se incorporan mediante **cherry pick**, para no arrastrar cambios no relacionados.
- **[Midas Package Manager (MPM)](https://sre.google/sre-book/release-engineering/#packaging-8ksQTeum)**: empaqueta y distribuye software, con un nombre, un hash de versión y una firma. Etiquetas como `dev`, `canary` y `production` indican en qué punto del proceso está un paquete.
- **[Rapid](https://sre.google/sre-book/release-engineering/#rapid-m8sJcDux)**: se configura mediante *blueprints* que definen reglas de build, pruebas, despliegue y dueños de proyecto. Los flujos de trabajo corren como jobs de **Borg** ([descripción completa en el libro](https://sre.google/sre-book/production-environment/#managing-machines-XQsKIBTq)) y despachan miles de releases en paralelo.
- **[Sisyphus](https://sre.google/sre-book/release-engineering/#deployment-dbsMi8um)**: un framework de rollout creado por SRE. Controla el despliegue por etapas —actualizando todo de una vez o escalando desde un clúster hasta todos a lo largo de horas—.

El despliegue se diseña en torno al **perfil de riesgo** de un servicio: en desarrollo, builds cada hora con push automático; para servicios grandes, expansión progresiva; para infraestructura sensible, un rollout repartido en días.

**La velocidad de despliegue no es uniforme —se ajusta al riesgo de cada servicio—.**

## Gestión de la configuración

Los cambios de configuración son una fuente clásica de inestabilidad. El capítulo muestra cuatro modelos para distribuir la configuración, siempre versionada y bajo revisión de código:

1. **Mainline**: la configuración en la punta de la rama principal; simple, pero crea *skew* entre lo que está en el repositorio y lo que está corriendo.
2. **Mismo paquete**: binario y configuración juntos; más simple de desplegar, pero acopla a ambos.
3. **Paquetes separados**: aplica el principio hermético a la configuración. Puedes cambiar un solo flag sin recompilar el binario.
4. **Almacén externo**: la configuración que cambia con frecuencia vive en **Chubby** ([servicio de bloqueo](https://sre.google/sre-book/production-environment/#lock-service-jWsjIlcM)) o en **Bigtable** ([almacenamiento](https://sre.google/sre-book/production-environment/#storage-jWsvt4TM)).

La idea es que la configuración es código de primera clase, con su propio versionado, revisión y rollout.

**Una configuración mal gestionada derriba sistemas igual que el mal código.**

## No es solo para Google

El capítulo cierra con un recordatorio: con las herramientas correctas, la automatización y políticas bien definidas, hacer release de software debería ser **tan simple como presionar un botón**. Las empresas de cualquier tamaño enfrentan las mismas preguntas: ¿cómo versionas los paquetes? ¿Builds continuos o periódicos? ¿Con qué frecuencia haces release? ¿Qué política de configuración usas?

Y, más importante aún, la ingeniería de release debe considerarse **desde el principio** —no añadirse después—. Es más barato poner buenas prácticas y procesos desde el inicio que adaptar un sistema legado más tarde.

**La ingeniería de release es una inversión de base, no un parche de fin de proyecto.**

## Qué me llevo de este capítulo

Cuando leo sobre ingeniería de release, vuelvo directo al módulo de **Puppet** que escribí en **Soluti**. El sistema de emisión de certificados digitales estaba escrito en **PHP** y corría en **Apache**. Las versiones se guardaban en **Git** (GitLab), y desarrollé un módulo de Puppet que obtenía los archivos de la aplicación por número de versión, comparaba las diferencias con lo que había en el servidor y reemplazaba solo lo que había cambiado.

El módulo también codificaba los pasos de cada actualización: reiniciar el servicio, aplicar los cambios de configuración. En otras palabras, el *qué* (qué versión distribuir) y el *cómo* (qué hacer después de distribuir) se convirtieron en código —y cualquier servidor podía provisionarse de la misma forma—. Era, en esencia, el mismo diseño que propone el capítulo, solo que a la escala de una operación pequeña.

El capítulo describe la disciplina a la escala de Google, con Rapid, MPM y Sisyphus —herramientas nacidas de la necesidad de operar a otra magnitud—. No éramos Google, y no necesitábamos serlo: el principio era el mismo, adaptado a las herramientas y al tamaño de lo que teníamos. Lo que de verdad tenía era **reproducibilidad práctica** —la misma versión de Git producía el mismo entorno— y la certeza de que el camino del código a producción ya no dependía de la memoria humana. El canarying por etapas y los controles finos de políticas son capas que agregas cuando la escala lo exige; lo esencial —el versionado, la repetibilidad y tratar el release como código— ya estaba ahí.

El resultado fue concreto: la entrega pasó de días a minutos. No porque tuviéramos el pipeline de Google, sino porque **el release dejó de ser un paso manual** —se convirtió en un camino repetible, el mismo para cualquier servidor—.

**Aprendí lo esencial por las malas: sin proceso, "funciona en mi máquina" se convierte en el plan de deploy.**

## Próximos capítulos

En el próximo post, hablaré del **Capítulo 9: Simplicidad**. Es el capítulo que defiende lo "aburrido y predecible" frente a la complejidad innecesaria —y muestra por qué, en operaciones, menos es casi siempre más—.

Sigue la serie en [/series/sre/](/es/series/sre/).
