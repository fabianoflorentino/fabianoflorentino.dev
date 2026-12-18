---
date: '2026-04-09T20:58:30Z'
draft: false
title: 'Arquitectura Hexagonal en la práctica (con Go, sin buzzwords)'
translationKey: arquitetura-hexagonal
tags: [post, go, architecture, hexagonal]
mermaid: true
image: /images/arquitetura-hexagonal.png
---

> Si tu regla de negocio depende de `*sql.DB`, `http.Request` o de cualquier detalle técnico, entonces tu sistema ya está acoplado; solo que aún no has sentido el impacto.

## ¿Qué es la Arquitectura Hexagonal?

La Arquitectura Hexagonal — también conocida como **Puertos y Adaptadores** — es un patrón creado por [**Alistair Cockburn**](https://alistaircockburn.com/) en 2005. La idea central es simple: **aislar la lógica de negocio de todos los detalles técnicos** (base de datos, HTTP, colas de mensajes, etc.).

El nombre "hexagonal" no es especial en sí mismo: el hexágono es solo una representación visual que deja claro que existen múltiples puntos de entrada y salida en el sistema, sin jerarquía entre ellos.

Si nunca habías oído hablar de esto, piénsalo así:

> Imagina tu sistema como una caja. Dentro de la caja vive la lógica de negocio. Fuera de la caja están los detalles: la base de datos que elegiste, el framework HTTP, las APIs de terceros. La arquitectura hexagonal define cómo se comunican esos dos mundos sin que uno invada al otro.

---

## ¿Por qué importa esto?

La mayoría de los proyectos empiezan organizados y se vuelven difíciles de mantener con el tiempo. El patrón es casi siempre el mismo:

* una ruta HTTP llama a un servicio
* el servicio llama a un repositorio
* el repositorio habla directamente con la base de datos

Al principio parece limpio. Después de algunos meses, aparecen los problemas:

* necesitas cambiar de base de datos -> tocas varias capas
* quieres probar una regla de negocio -> te obligas a levantar una base de datos
* cambias el framework -> reescribes la mitad del sistema
* las reglas de negocio empiezan a depender de `*sql.DB`, `http.Request`, `os.Getenv`...

El problema no es la división en capas en sí. El problema es la **dirección de la dependencia**: la lógica de negocio queda acoplada a elecciones técnicas y detalles de implementación.

---

## El punto de inflexión

La arquitectura hexagonal invierte esto:

> **Los detalles técnicos dependen de la lógica de negocio — nunca al revés.**

Para lograrlo, usa dos conceptos:

**Puerto (Port):** una interfaz definida por el dominio que describe lo que necesita — sin decir cómo.

**Adaptador (Adapter):** una implementación concreta de esa interfaz, que conecta el dominio con la tecnología real (base de datos, HTTP, cola, etc.).

Visualmente:

```mermaid
flowchart TB
    HTTP([HTTP]) --> D
    CLI([CLI]) --> D
    GRPC([gRPC]) --> D

    subgraph D["DOMAIN (business rules + ports)"]
    end

    D --> PG([Postgres])
    D --> MG([Mongo])
    D --> EXT([External API])
```

El dominio permanece en el centro. Todo lo que está a su alrededor implementa las interfaces que el dominio definió.

---

## ¿Por qué Go encaja tan bien aquí?

Go tiene un sistema de interfaces implícitas: **no necesitas declarar que un struct implementa una interfaz**. Solo necesita tener los métodos requeridos.

Eso elimina el acoplamiento en el momento de la definición:

```go
// the domain defines the interface
type UserRepository interface {
    Save(user User) error
}

// infrastructure implements it - with no explicit reference back to the domain contract declaration
type PostgresRepo struct { db *sql.DB }

func (r *PostgresRepo) Save(user domain.User) error { ... }
```

`PostgresRepo` implementa `UserRepository` automáticamente. El dominio no sabe — y no necesita saber — que `PostgresRepo` existe.

Además, Go fomenta la composición mediante interfaces pequeñas, lo que encaja directamente con el concepto de puertos bien definidos.

---

## Ejemplo completo: registrar un usuario

Vamos a construirlo desde cero, capa por capa.

### 1. Dominio — el corazón del sistema

```go
package domain

// User is the main entity - it only exists in the domain.
type User struct {
    Email string
}

// UserRepository is a port: it defines what the domain needs,
// without knowing who will implement it.
type UserRepository interface {
    Save(user User) error
}

// UserService contains business logic.
// It depends only on the interface - never on Postgres, Mongo,
// or any other technical detail.
type UserService struct {
    repo UserRepository
}

func NewUserService(repo UserRepository) *UserService {
    return &UserService{repo: repo}
}

func (s *UserService) Register(email string) error {
    // validation, business rules, domain events...
    user := User{Email: email}
    return s.repo.Save(user)
}
```

`UserService` no importa `database/sql`. No importa ningún framework. Solo conoce `UserRepository`, una interfaz que él mismo definió.

---

### 2. Adaptador — el puente hacia la base de datos

```go
package postgres

import (
    "database/sql"
    "yourapp/domain"
)

// PostgresUserRepository is an adapter: it implements domain.UserRepository
// using Postgres as the concrete technology.
type PostgresUserRepository struct {
    db *sql.DB
}

func NewPostgresUserRepository(db *sql.DB) *PostgresUserRepository {
    return &PostgresUserRepository{db: db}
}

func (r *PostgresUserRepository) Save(user domain.User) error {
    _, err := r.db.Exec("INSERT INTO users (email) VALUES ($1)", user.Email)
    return err
}
```

Este archivo conoce el dominio — pero el dominio no conoce este archivo. La dependencia fluye en una sola dirección.

---

### 3. Wiring — conectando las piezas

```go
package main

import (
    "yourapp/domain"
    "yourapp/postgres"
)

func main() {
    db := setupDatabase() // infrastructure detail

    repo := postgres.NewPostgresUserRepository(db)
    service := domain.NewUserService(repo)

    if err := service.Register("user@example.com"); err != nil {
        panic(err)
    }
}
```

`main` es el único lugar que lo sabe todo. Ensambla las piezas. El dominio nunca ve la base de datos.

---

## Lo que esto resuelve en la práctica

### Tests sin infraestructura

Para probar `UserService`, solo necesitas un repositorio falso que cumpla la interfaz:

```go
type FakeUserRepository struct {
    saved []domain.User
}

func (f *FakeUserRepository) Save(user domain.User) error {
    f.saved = append(f.saved, user)
    return nil
}

func TestRegister(t *testing.T) {
    repo := &FakeUserRepository{}
    service := domain.NewUserService(repo)

    err := service.Register("test@example.com")
    if err != nil {
        t.Fatal(err)
    }
    if len(repo.saved) != 1 {
        t.Fatal("user was not saved")
    }
}
```

Sin base de datos. Sin Docker. Sin preparación de entorno. El test corre en milisegundos.

---

### Cambiar de tecnología sin tocar el dominio

¿Quieres migrar de Postgres a MongoDB?

Crea un nuevo adaptador que implemente `UserRepository`. El dominio no cambia ni una sola línea.

---

### Añadir un nuevo punto de entrada

¿Quieres exponer el mismo `UserService` por HTTP y por gRPC?

Crea un adaptador HTTP y un adaptador gRPC, ambos llamando al mismo servicio de dominio.

---

## Estructura de carpetas sugerida en Go

```bash
yourapp/
|-- domain/
|   |-- user.go          # entity + interface (port)
|   `-- user_service.go  # business logic
|-- adapters/
|   |-- postgres/
|   |   `-- user_repo.go # database adapter
|   `-- http/
|       `-- user_handler.go # HTTP adapter
`-- main.go              # wiring
```

Simple. Cada carpeta tiene una responsabilidad clara. `domain/` nunca importa nada de `adapters/`.

---

## Cuándo usarlo — y cuándo no

**Tiene sentido cuando:**

* el sistema tiene reglas de negocio reales que necesitan protección
* necesitas probar la lógica sin depender de la base de datos ni de servicios externos
* hay una posibilidad real de cambiar de tecnología en el futuro

**No tiene sentido cuando:**

* es un CRUD simple con poca lógica de negocio
* el proyecto es pequeño y la complejidad no se justifica
* todavía estás explorando el problema

La arquitectura hexagonal no es una bala de plata. Es una herramienta para un problema específico: **desacoplar la lógica de negocio de los detalles técnicos**.

---

## Resumen

| Concepto | Qué es |
| --- | --- |
| **Dominio** | La lógica de negocio — lo que el sistema realmente hace |
| **Puerto** | Una interfaz definida por el dominio |
| **Adaptador** | Una implementación concreta de un puerto |
| **Wiring** | El punto que conecta todo (normalmente `main`) |

La idea clave: **las dependencias siempre apuntan hacia adentro** — hacia el dominio, nunca en sentido contrario.

En Go, esto se siente natural. Las interfaces implícitas, la composición y la ausencia de herencia hacen que este patrón sea directo de implementar sin ceremonias innecesarias.

---

## Referencias

[https://alistair.cockburn.us/hexagonal-architecture](https://alistair.cockburn.us/hexagonal-architecture)  
[Introducao a arquitetura hexagonal | Arquitetura Hexagonal em GoLang](https://www.youtube.com/watch?v=wYyHZL1r7dQ)  
[What is hexagonal architecture?](https://ttemporin.dev/o-que-e-arquitetura-hexagonal/)
