---
date: '2026-02-26T15:33:49Z'
draft: false
title: 'Principio de Inversión de Dependencias'
translationKey: dependency_inversion_principle
tags: [post, go, architecture, solid, dip]
series: SOLID
image: /images/DIP.png
---

Este post es la parte 5 de una serie sobre SOLID. Sigue los demás artículos a través de la etiqueta [/solid](/es/tags/solid/).

## Principio de Inversión de Dependencias

El **Principio de Inversión de Dependencias (DIP)** es el último principio SOLID, y posiblemente el más desafiante cuando hablamos de arquitectura.

> Los módulos de alto nivel no deberían depender de los módulos de bajo nivel. Ambos deberían depender de abstracciones.
> Las abstracciones no deberían depender de los detalles. Los detalles deberían depender de las abstracciones.

A primera vista, suena como "otro principio sobre interfaces". Pero lo que realmente busca resolver es más profundo: **proteger lo que es estable (las reglas de negocio) de lo que es volátil (la infraestructura)**.

---

## Entendiendo alto nivel vs bajo nivel

* **Alto nivel** → reglas de negocio (casos de uso, dominio)
* **Bajo nivel** → base de datos, HTTP, cola, sistema de archivos, framework
* **Abstracción** → en Go, normalmente una interfaz

Tradicionalmente, los sistemas se estructuraban así:

```txt
UserService → Database
```

La lógica de negocio depende directamente de la tecnología.

DIP propone invertir esa dirección:

```txt
UserService → Interface ← Database
```

La infraestructura depende del dominio de alto nivel, mientras que el dominio depende de una abstracción. Esa es la "inversión".

---

## Estructura tradicional

```go
package main

import "database/sql"

type UserService struct {
    db *sql.DB
}

func (s *UserService) Create(name string) error {
    _, err := s.db.Exec("INSERT INTO users (name) VALUES ($1)", name)
    return err
}
```

## Qué intenta resolver DIP

* El dominio depende directamente de la base de datos
* Probar requiere infraestructura
* Cambiar de base de datos rompe el código
* Las reglas de negocio están acopladas a detalles de implementación

Aquí el módulo de alto nivel (`UserService`) depende directamente del módulo de bajo nivel (`sql.DB`).

El problema no es "solo" el acoplamiento. El problema es depender de algo **menos estable** que tus reglas de negocio. Las bases de datos cambian, los frameworks cambian, los drivers cambian.

Las reglas de negocio deberían cambiar menos.

---

## Aplicando DIP

### Crear una abstracción

```go
type UserRepository interface {
    Save(name string) error
}
```

Creamos una abstracción que representa *qué* hay que hacer —guardar un usuario— sin decir *cómo*.

### El servicio depende de la abstracción

```go
type UserService struct {
    repo UserRepository
}

func (s *UserService) Create(name string) error {
    return s.repo.Save(name)
}
```

Ahora el dominio no sabe si es Postgres, MongoDB, memoria o una API externa. Solo sabe que hay algo que puede guardar usuarios.

Depende de algo más estable que un driver de base de datos.

---

### La infraestructura depende de la abstracción

```go
type PostgresUserRepository struct {
    db *sql.DB
}

func (r *PostgresUserRepository) Save(name string) error {
    _, err := r.db.Exec("INSERT INTO users (name) VALUES ($1)", name)
    return err
}
```

Ahora el detalle depende de la abstracción; el dominio depende de la abstracción; el dominio no depende del detalle. Esa es la inversión que propone DIP.

---

### Testing

```go
type InMemoryUserRepository struct {
    users []string
}

func (r *InMemoryUserRepository) Save(name string) error {
    r.users = append(r.users, name)
    return nil
}
```

Ahora podemos probar la lógica de negocio sin ninguna dependencia externa. Esa es una de las mayores ganancias de DIP: **testabilidad y aislamiento del dominio**.

---

## DIP no es "usar interfaces para todo"

Un error común es pensar que DIP significa:

> "Crear siempre una interfaz"

No exactamente.

DIP se trata de la **dirección de la dependencia** y de **depender de algo más estable**.

Crear abstracciones cuando hay una dependencia externa, variación esperada, y quieres proteger algo importante. Crear interfaces en todas partes lleva a una complejidad innecesaria y sobreingeniería. DIP no es un dogma, es una estrategia.

---

## DIP en Go

Go hace que DIP se sienta natural porque las interfaces son implícitas, pequeñas, orientadas al comportamiento y pueden definirse donde se usan. Una práctica poderosa de Go es:

> Define la interfaz donde se usa, no donde se implementa.

Esto mantiene al dominio en control de sus propias dependencias.

---

## Conclusión

DIP protege tus reglas de negocio de la infraestructura. Asegura que tu dominio dependa de algo más estable que una base de datos, un framework o una API externa. Mejora la testabilidad, la flexibilidad y el aislamiento del dominio.

> Tu dominio no debería saber que existe el mundo exterior.

Pero no conviertas esto en dogma. Si no hay inestabilidad, ni variación, ni riesgo, quizá todavía no necesitas una abstracción.

Cuando la necesites, refactoriza.

Si seguiste la serie hasta aquí, ahora tienes más que cinco principios: tienes una lente arquitectónica para tomar decisiones con más claridad, menos acoplamiento y mucha más predictibilidad.

Y en el mundo real, eso importa.

---

## Referencias

* [Wikipedia](https://pt.wikipedia.org/wiki/Princ%C3%ADpio_da_invers%C3%A3o_de_depend%C3%AAncia)
* [Object Mentor](http://objectmentor.com/resources/articles/dip.pdf)
* [Blog Clean Coder](https://blog.cleancoder.com/uncle-bob/2020/10/18/Solid-Relevance.html)
