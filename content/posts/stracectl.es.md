---
date: '2026-03-19T00:00:00Z'
draft: false
title: '¿Conoces strace?'
translationKey: stracectl_introducao
tags: [strace, linux, operating system]
image: /images/strace-banner.png
---

En la primera semana de marzo, **[LinuxTips](https://linuxtips.io/)**, junto con **[Jefferson](https://www.linkedin.com/in/jefersonfernando/)**, organizó un evento online 100% gratuito sobre DevOps y todo lo que rodea a esta área: la **[DevOps Week](https://linuxtips.io/semana-devops)**.

El evento contó con charlas de varios profesionales, y en el primer día Jefferson presentó sobre el profesional de TI en la era Cloud Native.

En el segundo día, habló sobre cómo construir infraestructura con Linux y Terraform. En un momento de la charla, mencionó cómo los administradores de sistemas de la vieja escuela (sysadmins) dominaban muchas herramientas de troubleshooting — y que, si no conocías `strace`, no eras un "Sysadmin de verdad".

No dijo exactamente eso… pero así me sentí 😅

En ese momento, me descubrí pensando en lo poco que había usado esta herramienta a lo largo de mi carrera. Y, como un gran profesor, dio una breve introducción a `strace`, mostrando lo poderosa que puede ser para entender qué está pasando con un proceso.

Después de la charla, abrí una terminal y ejecuté `strace`. Y entonces entendí por qué nunca lo había usado tanto.

La salida es extremadamente verbosa. Es el tipo de herramienta que exige práctica — y un buen entendimiento de cómo funciona el sistema operativo — para realmente extraer valor.

Poco después, recordé una conversación entre **[Fábio Akita](https://akitaonrails.com/)** y **[Mano Dayvin](https://manodeyvin.com.br/)** sobre crear cosas con IA y el llamado vibe coding. Vale la pena ver su charla, ***[The Farce Is Over: Akita, Montano and Deyvin admitted they are vibe coders](https://www.youtube.com/live/G_8uG1Ot0yo?si=naIXW1A7mjNL41Ud)***

Y entonces surgió la idea:

Si la burbuja dev solo habla de **IA**, ¿por qué no usar el mismo enfoque para aprender mejor `strace` — y, al mismo tiempo, explorar y aprender el proceso de construir una herramienta desde cero?

---

## ¿stracectl?

¿Por qué *stracectl*?

Siguiendo el patrón de muchas herramientas escritas en Go que usan `ctl` en el nombre (`kubectl`, `etcdctl`, `consulctl`, etc.), `stracectl` es un intento de hacer el uso de `strace` más accesible.

`strace` es poderoso — pero la experiencia de uso no ayuda. Recibes una cantidad enorme de información, con poca estructura, y necesitas cierto esfuerzo y conocimiento tanto del sistema operativo como del proceso monitoreado para convertir la salida en comprensión.

La propuesta de `stracectl` es simple:

> convertir un flujo crudo de syscalls, procesos e hilos en algo amigable.

Un wrapper en Go que ejecuta `strace` y transforma su salida en algo más legible, organizado y amigable.

---

## El proyecto

El desarrollo comenzó con el objetivo de crear un wrapper simple para `strace` y una TUI (Text User Interface) para visualizar syscalls y procesos de forma más agradable que el `strace` tradicional.

Pero, recordando las charlas de Jefferson sobre Cloud Native e infraestructura, empecé a pensar en cómo podría usar `stracectl` para analizar aplicaciones ejecutándose en Kubernetes.

Entonces surgió la idea del modo sidecar, donde `stracectl` se ejecuta como un contenedor auxiliar, recopilando datos y exponiéndolos vía una API HTTP — y el dashboard web se convirtió naturalmente en parte del proyecto.

El proyecto ganó muchas funcionalidades, pero la idea central siempre fue la misma: hacer que `strace` sea más accesible y útil, especialmente para quienes no tienen mucha experiencia con él.

Así surgió la idea de crear un sitio web con documentación y ejemplos de cómo usar `stracectl` en diferentes escenarios, desde el uso local hasta el análisis de contenedores como sidecar dentro de un clúster de Kubernetes.

Así, el proyecto se convirtió en un pequeño ecosistema:

* Una **TUI interactiva (estilo htop)** para explorar syscalls en tiempo real
* Un **modo sidecar HTTP**, pensado para Kubernetes
* Un **sitio con documentación y ejemplos**
* Un **README muy completo**, que funciona casi como una guía de aprendizaje
* Flujos de trabajo documentados (live tracing, attach, replay, sidecar, etc.)

Durante el desarrollo, me di cuenta de que construir la herramienta no basta. También es necesario crear una experiencia de aprendizaje, documentación clara y ejemplos prácticos para que las personas realmente puedan usar `stracectl` y entender el valor que aporta.

---

## Cómo funciona

En lugar de mostrar cada syscall o proceso en ejecución de forma aislada, `stracectl` realiza agregaciones en tiempo de ejecución, mostrando:

* Cuántas veces se llamó cada syscall
* Cuánto tardan (latencia)
* Tasa de error
* Clasificación por categoría (I/O, FS, NET, MEM, PROC)

Todo esto aparece en un dashboard interactivo, donde puedes navegar, ordenar y abrir detalles.

La idea es pasar de:

> "un log gigante e ilegible"

a:

> "un mapa del comportamiento del proceso"

---

Desde aquí vale la pena explorar cada parte de `stracectl` con más calma. Dejo un breve resumen, pero puedes consultar la documentación completa en el sitio web del proyecto — hay más ejemplos visuales y flujos de trabajo bien explicados.

---

### TUI interactiva

La interfaz de terminal probablemente es el primer contacto con `stracectl`.

Funciona como un "htop para syscalls", permitiendo navegar, ordenar y abrir detalles en tiempo real.

**Pantalla principal:**

![TUI 1](/images/tui_1.jpg)

**Detalles:**

![TUI 2](/images/tui_2.jpg)

**Logs:**

![TUI 3](/images/tui_3.jpg)

**Archivos abiertos:**

![TUI 4](/images/tui_4.jpg)

---

### Agregación de syscalls

En lugar de lidiar con líneas infinitas de logs, el proyecto agrupa las llamadas por tipo y muestra métricas relevantes como latencia, volumen y errores.

Esto cambia por completo cómo lees la salida.

---

### Modo sidecar (HTTP + Web)

`stracectl` puede ejecutarse como sidecar y exponer datos vía HTTP.

Esto incluye:

* API JSON
* WebSocket para streaming
* Dashboard web
* Métricas de Prometheus

---

### Dashboard web

Además de la TUI, existe una interfaz web que consume datos del modo sidecar.

Facilita la visualización y el intercambio de análisis.

**Dashboard web:**

![Dashboard web](/images/dashweb_1.png)

**Detalles del proceso:**

![Dashboard web details](/images/dashweb_5.png)

**Live tracing:**

![Live tracing](/images/dashweb_2.png)

**API:**

![API](/images/dashweb_3.png)

![API](/images/dashweb_6.png)

**Archivos abiertos:**

![Open files](/images/dashweb_4.png)

---

### Análisis de reporte / post-mortem

Puedes tomar un log generado con `strace` y reproducir el análisis más tarde.

Esto es útil para investigaciones offline o para compartir contexto.

**Reporte:**

![Report](/images/report.png)

---

### Métricas de Prometheus

Las métricas expuestas permiten la integración con herramientas de observabilidad.

![Prometheus](/images/metrics.png)

---

Una nota al margen: la idea de usar eBPF surgió de una sugerencia de **[Mateus Prado](https://www.linkedin.com/in/mateusprado)**. Estoy participando en su mentoría de System Design y le pedí su opinión sobre el proyecto — él sugirió usar eBPF para recopilar datos y depender menos de `strace`. Si te interesa la mentoría, aquí va un consejo: ***[System Design Mentorship with Mateus Prado](https://www.skool.com/kyukoda/about)***

### Backend respaldado por eBPF

El soporte para eBPF permite recopilar datos con menos overhead en algunos escenarios.

Más que eso, abre puertas a un mejor entendimiento del kernel y a la observabilidad moderna.

---

### Sidecar y observabilidad

Uno de los puntos más interesantes del proyecto es el modo sidecar. En lugar de depender de una terminal, `stracectl` puede exponer todo a través de una API HTTP:

* JSON
* Métricas de Prometheus

Esto permite, por ejemplo:

* Analizar un contenedor ejecutándose en Kubernetes sin acoplarse a una terminal
* Integrarse con dashboards y herramientas de observabilidad
* Compartir el análisis con otras personas en tiempo real

## Más que código

Una cosa quedó clara durante el proceso: construir la herramienta no basta.

También fue necesario:

* Crear un **sitio** para explicar el proyecto
* Escribir documentación para diferentes escenarios
* Organizar flujos de uso (live, replay, sidecar, attach)
* Pensar en la experiencia de alguien que nunca usó `strace`

Esto resultó ser tan importante como el código en sí. El proyecto no está terminado; todo es parte de un experimento de aprendizaje y construcción, pero la idea es hacerlo accesible y útil — y eso exige crear una buena experiencia de aprendizaje, no solo una herramienta.

---

## Casos de uso

En la práctica, `stracectl` ayuda en situaciones como:

* Diagnosticar cuellos de botella de I/O
* Entender patrones de error recurrentes (p. ej., `ENOENT` repetido)
* Explorar el comportamiento de la aplicación en tiempo de ejecución
* Depurar contenedores de forma menos invasiva

Pero quizás el uso más interesante es:

> aprender cómo funciona realmente el sistema operativo

---

## Conclusión

`stracectl` comenzó como un intento de entender mejor `strace`. En el camino, se convirtió en:

* un proyecto modelo de cómo construir una herramienta desde cero en medio del hype de la IA
* un laboratorio de aprendizaje
* y un ejercicio de construir tanto una herramienta como la documentación/experiencia a su alrededor

Menos sobre la "herramienta perfecta"… Más sobre hacer visible algo que siempre estuvo ahí — pero que era difícil de ver.

Te invito a visitar el sitio web del proyecto para más detalles, ejemplos y documentación: ***[https://fabianoflorentino.github.io/stracectl/](https://fabianoflorentino.github.io/stracectl/)***

Y, por supuesto, el código está abierto en GitHub: ***[https://github.com/fabianoflorentino/stracectl](https://github.com/fabianoflorentino/stracectl)***

¡Espero tus comentarios, sugerencias y contribuciones para hacer `stracectl` aún más útil y accesible para la comunidad! 🚀
