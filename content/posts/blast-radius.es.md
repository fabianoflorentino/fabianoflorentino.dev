---
date: '2026-09-17T00:00:00Z'
draft: false
title: 'Blast Radius: cómo una metáfora militar se convirtió en un principio de diseño en sistemas distribuidos'
translationKey: blast_radius
tags: [post, distributed-systems, architecture, system-design, reliability, cloud]
mermaid: true
image: /images/blast-radius.png
---

Si trabajas con sistemas distribuidos, SRE o cloud, ya has escuchado la pregunta:

> "Si este servicio se cae, ¿qué pasa?"

Esa es, en la práctica, la definición operativa de **blast radius**.

Pero ¿de dónde salió este término? ¿Quién trajo este lenguaje a la ingeniería de software? La respuesta es más interesante de lo que parece, porque "blast radius" no nació en el software. Es una metáfora tomada directamente del vocabulario militar y de los explosivos.

## De dónde viene

Originalmente, el blast radius es el radio alrededor de una explosión que sufre los efectos de la onda expansiva. Es un término asociado a explosivos, armas y detonaciones.

La idea trasladada a los sistemas es casi literal: **una falla es la explosión; el conjunto de componentes y usuarios afectados es el blast radius.**

```mermaid
flowchart TD
    F["FAILURE 💥"] --> S["Service"]
    S --> A1["Affected component"]
    S --> A2["Affected component"]
    S --> A3["Affected component"]

    style F fill:#e74c3c,stroke:#333,color:#fff
    style A1 fill:#f39c12,stroke:#333
    style A2 fill:#f39c12,stroke:#333
    style A3 fill:#f39c12,stroke:#333
```

## Pero ¿cuándo entró esto al software?

Aquí hay una distinción importante: **no parece existir un único inventor documentado** del término en el software.

El concepto de confinar fallas es mucho más antiguo que el término. Principios como [*least privilege*](https://www.ibm.com/br-pt/think/topics/principle-of-least-privilege) ya buscaban limitar lo que una falla o un compromiso podía alcanzar. El patrón [**bulkhead**](https://fidelissauro.dev/bulkheads/) usa exactamente la misma idea: dividir un sistema en compartimentos para que un problema en uno no hunda todo el barco.

Lo que ocurrió en la práctica fue una evolución gradual:

```mermaid
flowchart LR
    A["Military<br/><i>what area will be hit?</i>"] --> B["Security<br/><i>how much of the system will be compromised?</i>"]
    B --> C["Distributed systems<br/><i>how much will be hit by the failure?</i>"]
    C --> D["SRE / Cloud<br/><i>how many users, regions, and services?</i>"]

    style A fill:#8e44ad,stroke:#333,color:#fff
    style B fill:#2980b9,stroke:#333,color:#fff
    style C fill:#27ae60,stroke:#333,color:#fff
    style D fill:#e67e22,stroke:#333,color:#fff
```

## Google SRE popularizó la idea

El concepto se fortaleció especialmente con la cultura de **Site Reliability Engineering**.

Google empezó a tratar explícitamente el tamaño de una falla como algo que debía controlarse desde la arquitectura. Hoy, la documentación de Google habla abiertamente de *"reducir el blast radius"* mediante despliegues graduales, canary releases y particionamiento.

El Google SRE Workbook usa la expresión de forma consistente al hablar de incidentes y postmortems. En un caso documentado, una automatización acabó afectando máquinas globalmente; tras las correcciones, Google reporta que el segundo incidente tuvo su **blast radius reducido**.

En un podcast oficial de Google SRE, los ingenieros discuten *"limit blast radius"* como un objetivo explícito de las migraciones, usando despliegues graduales para controlar el impacto.

No es una metáfora ocasional. Se convirtió en parte del vocabulario operacional.

### Google Workspace: un caso concreto

En 2025, ingenieros de Google describieron una arquitectura en la que la infraestructura de Google Workspace está dividida en **particiones**, permitiendo aplicar un cambio a una partición a la vez:

```mermaid
flowchart TD
    GW["Google Workspace"] --> PA["Partition A"]
    GW --> PB["Partition B"]
    GW --> PC["Partition C"]

    PA --> UA["users"]
    PB --> UB["users"]
    PC --> UC["users"]

    style GW fill:#4285F4,stroke:#333,color:#fff
    style PA fill:#27ae60,stroke:#333,color:#fff
    style PB fill:#27ae60,stroke:#333,color:#fff
    style PC fill:#27ae60,stroke:#333,color:#fff
```

Si el deploy se rompe en la Partición B:

```mermaid
flowchart TD
    D["Deploy 💥"] --> PB["Partition B ❌"]
    PA["Partition A ✅"] -.-> OK["isolated"]
    PC["Partition C ✅"] -.-> OK

    style D fill:#e74c3c,stroke:#333,color:#fff
    style PB fill:#e74c3c,stroke:#333,color:#fff
    style PA fill:#27ae60,stroke:#333,color:#fff
    style PC fill:#27ae60,stroke:#333,color:#fff
```

En lugar de afectar todo el entorno de producción, solo una fracción de los usuarios se ve impactada. Google llama a esto explícitamente *"limiting the blast radius"*.

## AWS lo convirtió en un principio arquitectónico

En la cultura de arquitectura de AWS, el blast radius se convirtió prácticamente en un principio de diseño.

AWS usa el concepto para discutir:

- Availability Zones y Regions
- cuentas y aislamiento de workloads
- cells y shards
- despliegues graduales
- permisos IAM (*least privilege*)
- aislamiento de dependencias

La **arquitectura basada en celdas (cell-based)** se describe precisamente como una forma de limitar el blast radius:

```mermaid
flowchart TD
    S["SERVICE"] --> CA["Cell A<br/>10% users"]
    S --> CB["Cell B<br/>30% users"]
    S --> CC["Cell C<br/>60% users"]

    style S fill:#FF9900,stroke:#333,color:#fff
    style CA fill:#27ae60,stroke:#333,color:#fff
    style CB fill:#e74c3c,stroke:#333,color:#fff
    style CC fill:#27ae60,stroke:#333,color:#fff
```

Si la Celda B falla, no tienes una falla global. AWS incluso describe **shuffle sharding** como una técnica para reducir aún más la cantidad de clientes que comparten el mismo dominio de falla.

Un ingeniero de Amazon describió una vez el problema de una librería distribuida a decenas de miles de repositorios como un *"big blast radius"*, mostrando que el concepto no se restringe a la infraestructura — también se aplica a cambios de software y dependencias.

En AWS re:Invent 2018, Peter Vosshall dio una presentación titulada [How AWS Minimizes the Blast Radius of Failures](https://www.youtube.com/watch?v=swQbA4zub20).

## La conexión con Bulkhead

Vale la pena mantener esta distinción:

- **Bulkhead** es el mecanismo de aislamiento.
- **Blast radius** es el tamaño del daño/impacto.

```mermaid
flowchart LR
    subgraph Bulkhead A
        SA["Service A"]
    end
    subgraph Bulkhead B
        SB["Service B"]
    end

    SA -->|💥 failure| X["A ❌"]
    SB --> Y["B ✅"]

    style SA fill:#e74c3c,stroke:#333,color:#fff
    style SB fill:#27ae60,stroke:#333,color:#fff
    style X fill:#c0392b,stroke:#333,color:#fff
    style Y fill:#27ae60,stroke:#333,color:#fff
```

El bulkhead **limitó** el blast radius. El impacto de la falla quedó contenido y el Servicio B no se vio afectado.

## El canary deployment también trata de esto

```mermaid
flowchart TD
    D1["Deploy 1%"] -->|"problem?"| R1["rollback"]
    D1 -->|"ok"| D5["Deploy 5%"]
    D5 -->|"problem?"| R2["rollback"]
    D5 -->|"ok"| D25["Deploy 25%"]
    D25 --> D50["Deploy 50%"]
    D50 --> D100["Deploy 100%"]

    style D1 fill:#27ae60,stroke:#333,color:#fff
    style D5 fill:#27ae60,stroke:#333,color:#fff
    style D25 fill:#27ae60,stroke:#333,color:#fff
    style D50 fill:#f39c12,stroke:#333
    style D100 fill:#f39c12,stroke:#333
    style R1 fill:#e74c3c,stroke:#333,color:#fff
    style R2 fill:#e74c3c,stroke:#333,color:#fff
```

El objetivo no es necesariamente evitar la falla. Es: **si va a explotar, que explote en pequeño.**

## Una definición práctica

AWS define el blast radius de forma bastante directa como el **máximo impacto que se puede sostener cuando ocurre una falla**.

Esto permite pensarlo casi como una propiedad arquitectónica:

> **Blast Radius** = número máximo de cosas que pueden verse afectadas por un único evento de falla

Y entonces surgen varias técnicas que probablemente ya usas sin llamarlas necesariamente "blast radius":

| Técnica | Qué limita |
| --- | --- |
| Circuit breaker | Falla en cascada |
| Timeout | Propagación de espera |
| Bulkhead | Recursos compartidos |
| Rate limiting | Sobrecarga |
| Canary deployment | Usuarios afectados por el deploy |
| Feature flag | Funcionalidad afectada |
| Sharding | Datos/usuarios |
| Arquitectura de celdas | Infraestructura |
| Multi-AZ | Falla de zona |
| Multi-región | Falla regional |
| IAM least privilege | Impacto de un compromiso |
| Aislamiento de cuentas | Impacto entre workloads |
| Cola | Propagación entre servicios |

## Un ejemplo práctico

Considera dos arquitecturas con la misma base de datos como dependencia:

**Arquitectura A** (blast radius grande):

```mermaid
flowchart TD
    PG["PostgreSQL 💥"] --> A["API A ❌"]
    PG --> B["API B ❌"]
    PG --> C["API C ❌"]

    style PG fill:#e74c3c,stroke:#333,color:#fff
    style A fill:#c0392b,stroke:#333,color:#fff
    style B fill:#c0392b,stroke:#333,color:#fff
    style C fill:#c0392b,stroke:#333,color:#fff
```

**Arquitectura B** (blast radius reducido):

```mermaid
flowchart TD
    PGA["PostgreSQL A 💥"] --> AA["API A ❌"]
    PGB["PostgreSQL B ✅"] --> AB["API B ✅"]

    style PGA fill:#e74c3c,stroke:#333,color:#fff
    style PGB fill:#27ae60,stroke:#333,color:#fff
    style AA fill:#c0392b,stroke:#333,color:#fff
    style AB fill:#27ae60,stroke:#333,color:#fff
```

La misma falla, un impacto mucho menor.

## ¿Quién "acuñó" el término?

No hay evidencia de que una persona específica en Google o AWS haya inventado el término. Lo que sí se puede documentar es esto:

| Período | Quién | Rol |
| --- | --- | --- |
| Pre-software | Ingeniería militar | Origen literal de la expresión |
| ~1990s | Comunidad de seguridad | Adaptación de la idea de un "área afectada" |
| ~2000s | Ingeniería de software | Aislamiento, bulkheads, dominios de falla |
| ~2010s | Google SRE | Lo convierte en lenguaje operacional de confiabilidad |
| ~2010s | AWS | Lo convierte en un principio arquitectónico de cloud |
| 2020s | SRE/Cloud en general | Se vuelve vocabulario general de sistemas distribuidos |

Google hoy usa la expresión de forma tan explícita que una publicación oficial de 2025 se titula literalmente *"Avoid global outages by partitioning cloud applications to reduce blast radius"*.

## Al final del día

"Reducir el blast radius" es una forma moderna de expresar una de las ideas más antiguas de la ingeniería: **aislar las cosas para que una falla no se convierta en una catástrofe sistémica**.

El término se fortaleció en SRE + cloud + sistemas distribuidos porque convierte una pregunta abstracta de confiabilidad en una muy concreta:

> **"Si esto explota ahora mismo, ¿qué exactamente se va con él?"**

Esa es una pregunta excelente para hacer durante la revisión de diseño de cualquier sistema distribuido.

## Referencias

- [Google SRE Workbook](https://sre.google)
- [Least Privilege Principle](https://www.ibm.com/br-pt/think/topics/principle-of-least-privilege)
- [Bulkhead Pattern](https://fidelissauro.dev/bulkheads/)
- [How AWS Minimizes the Blast Radius of Failures](https://www.youtube.com/watch?v=swQbA4zub20)
