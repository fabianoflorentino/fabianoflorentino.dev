---
date: '2026-11-25T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: La evolución de la automatización en Google'
translationKey: sre_chapter_07_evolution_of_automation
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-07.png
---

Este es el séptimo post de la serie sobre [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). Después de hablar de toil y de monitoreo, el libro se enfoca en la herramienta que promete resolver ambos: la automatización. El [capítulo 7](https://sre.google/sre-book/automation-at-google/) comienza con una corrección importante: **la automatización es un multiplicador de fuerza, no una panacea**.

## La automatización es un multiplicador de fuerza, no una panacea

El capítulo no vende la automatización como sinónimo de madurez. Muestra el valor real:

- **Consistencia**: los humanos realizan la misma tarea de formas ligeramente distintas; las máquinas no.
- **Una plataforma**: una corrección en el código vale para todos; un error también queda centralizado y visible.
- **Reparaciones más rápidas**: automatizar las fallas comunes reduce el MTTR y libera tiempo.
- **Acción más rápida**: el failover y el cambio de tráfico no deberían esperar a que alguien presione un botón.
- **Ahorro de tiempo**: la ganancia no es solo de quien escribió la automatización; es de todos los que ahora pueden ejecutar la tarea sin necesidad de entenderla por dentro.

Ese último punto es el más subestimado. Automatizar **desacopla al operador de la operación**. Una tarea que requería una persona con acceso y contexto pasa a ser ejecutable por cualquier persona autorizada —o por nadie, si el sistema puede cuidarse a sí mismo—.

Pero el capítulo también es honesto: automatizar sin entender solo multiplica el error en la misma dirección. Y la mejor solución no siempre es automatizar la tarea manual; a veces es **rediseñar el sistema para que esa tarea ya no exista**.

**La automatización sin entendimiento es solo una forma más rápida de fallar a escala.**

## La escalera de la automatización

El capítulo organiza la evolución en cinco niveles:

1. **Sin automatización**: el failover del master de la base de datos se hace manualmente.
2. **Automatización específica del sistema, mantenida externamente**: alguien tiene un script de failover en su directorio home.
3. **Automatización genérica, mantenida externamente**: el equipo agrega soporte de base de datos a un script genérico.
4. **Automatización específica del sistema, mantenida internamente**: la base de datos incluye su propio script de failover.
5. **Sistemas que no necesitan automatización**: la base de datos detecta el problema y hace el failover por sí misma.

La mayoría de las empresas se detiene en el nivel 2 o 3. El nivel 4 ya exige que el equipo que opera el servicio sea dueño de la automatización. El nivel 5 es el sistema autónomo: se monitorea a sí mismo, se repara a sí mismo y solo llama a un humano cuando realmente lo necesita.

El capítulo lo llama **autonomía**, no automatización. La diferencia no es semántica: la automatización ejecuta una receta; la autonomía toma decisiones dentro de límites seguros. Y, como nos recuerda el texto, la autonomía es difícil de adaptar después en sistemas grandes. Es más fácil diseñarla desde el principio.

**El objetivo no es automatizar la tarea manual; es diseñar el sistema para que no necesite pegamento externo.**

## La automatización es software

Herramientas como Puppet, Chef, cfengine e incluso Perl ofrecen distintos niveles de abstracción. Cuanto mayor es la abstracción, más fácil es razonar sobre ella —y peor es cuando se filtra—. El ejemplo del capítulo es simple: subir un binario parece atómico, pero la red puede fallar a mitad de camino, una máquina puede fallar y el clúster puede terminar con la mitad de la versión antigua y la mitad de la nueva.

La automatización también **envejece**. Los scripts creados para un escenario se convierten en deuda cuando el sistema cambia y nadie actualiza el script. El capítulo muestra **Prodtest**, que usaba pruebas de producción para detectar configuraciones inconsistentes. La evolución natural fue combinar cada prueba con una corrección **idempotente**: ejecutarla de nuevo no empeora el estado, y el proceso se puede repetir de forma segura.

Pero ese enfoque también tenía trampas: pruebas inestables, correcciones que no eran verdaderamente idempotentes y la tentación de centralizar todo en un equipo de "turnup". Cuando la automatización sale de las manos de quienes operan el servicio, los incentivos se tuercen: el equipo de turnup quiere velocidad ahora, pero no sufre la deuda técnica después. La lección fue mover la automatización hacia los dueños del servicio, con APIs, permisos y auditoría.

**La automatización que no se trata como software se convierte en deuda técnica con un cron.**

## Cuando la automatización se convierte en un riesgo

El capítulo tiene un ejemplo que debería perseguir a cualquiera que haya escrito un script de limpieza. Una automatización para el desmantelamiento de racks borraba los discos de las máquinas. Después de una falla, el proceso se reinició; el paso de borrado de discos recibió un conjunto vacío de máquinas. Pero en esa implementación, el conjunto vacío se interpretaba como "todo". Resultado: la automatización empezó a borrar discos en prácticamente toda la CDN de Google.

El sistema sobrevivió porque había capacidad planificada y réplicas, pero el episodio muestra el patrón: **la automatización puede habilitar fallas a escala**. La corrección llegó con verificaciones de sanidad, límites de tasa e idempotencia.

Hay otro costo menos obvio: la atrofia humana. Cuanto más cubre la automatización, menos practican las personas la operación manual. Cuando falla, nadie recuerda cómo actuar. Por eso el capítulo aboga por la introspección, la visibilidad y los simulacros regulares. La buena automatización no esconde el sistema; hace que el sistema sea más fácil de entender cuando algo sale mal.

**La confiabilidad es la característica fundamental —y la automatización solo ayuda si no quita el freno—.**

## Qué me llevo de este capítulo

En **Soluti**, la administración comenzó con **ShellScript y CronJobs**. Funcionaba para un entorno pequeño, pero no para un parque que creció de poco más de **20 servidores a 100 y luego 150**. El proceso de entrega seguía los requisitos de cumplimiento del regulador y era manual; cada entorno tomaba días.

Con **Puppet**, el proceso se convirtió en código. Desarrollé módulos versionados en GitLab para la configuración, el cumplimiento y el release de una aplicación PHP/Apache, incluyendo verificación de diferencias, configuración del servidor y reinicio de servicios. El tiempo de entrega bajó de días a minutos. Pero, mirando la escalera del capítulo, eso era **nivel 4 en partes**: automatización específica del sistema, mantenida internamente, aún dependiente de un humano para decidir cuándo ejecutarla.

En **2Com Consulting**, el camino fue parecido —y distinto—. Empecé con scripts de Shell para entregar monitoreo. Probé **Puppet**, pero el modelo servidor-agente, la infraestructura dedicada y la dependencia de una conexión estable jugaron en contra. La elección fue **Ansible**: sin agente, declarativo, SSH/WinRM. Con roles y playbooks versionados en GitLab, la entrega bajó de días a **30–40 minutos**, la fila de tickets se redujo **más del 60%** y el backlog de entregas se eliminó, atendiendo a una base de aproximadamente **700 clientes**.

Lo que no tenía era el nivel 5. Ni de cerca. Automatizaba tareas; no construía sistemas que se repararan solos. Y, al principio, tampoco trataba la automatización como software: el versionado, los README, la idempotencia y las pruebas llegaron por el dolor, no por método.

Hoy, trabajando en una plataforma de automatización en Go, veo el mismo patrón a otra escala: lo difícil no es ejecutar la tarea. Es mantener contratos, versiones, observabilidad y seguridad para que un cambio no rompa todo.

**Mi próximo nivel no es escribir más playbooks; es diseñar sistemas que necesiten menos pegamento.**

## Próximos capítulos

En el próximo post, hablaré del **Capítulo 8: Ingeniería de release** (_Release Engineering_). Es el capítulo que muestra por qué "funciona en mi máquina" no es un proceso de entrega —y qué separa un deploy de un release confiable—.

Sigue la serie en [/series/sre/](/es/series/sre/).
