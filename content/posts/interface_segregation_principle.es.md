---
date: '2026-02-19T17:52:53Z'
draft: false
title: 'Principio de Segregación de Interfaces'
translationKey: interface_segregation_principle
tags: [post, go, architecture, solid, isp]
series: SOLID
image: /images/ISP.png
---

Este post es la parte 4 de una serie sobre SOLID. Sigue los demás artículos a través de la etiqueta [/solid](/es/tags/solid/).

## Principio de Segregación de Interfaces (ISP)

El **Principio de Segregación de Interfaces** dice:

> Los clientes no deberían verse obligados a depender de métodos que no usan.

De forma más práctica:

> Es mejor tener muchas interfaces pequeñas y específicas que una interfaz grande y genérica.

Si SRP habla de la responsabilidad de las **clases**, ISP habla de la responsabilidad de las **interfaces**.

En Go, podemos pensar en las interfaces como contratos que definen el comportamiento esperado. ISP nos guía a mantener estos contratos pequeños y enfocados, para que los clientes no se vean obligados a implementar o depender de métodos que no tienen sentido para ellos.

---

## La interfaz que "hace de todo"

Imagina una API de usuarios simple. Empiezas con algo que parece conveniente:

```go
type UserRepository interface {
    Save(user User) error
    FindByID(id string) (User, error)
    Delete(id string) error
    CountActiveUsers() (int, error)
    GenerateReport() ([]byte, error)
}
```

Al principio parece bien. Pero fíjate en lo que está pasando: la interfaz mezcla múltiples responsabilidades:

* persistencia
* consultas
* métricas
* generación de reportes

Ahora imagina un caso de uso simple:

```go
type CreateUserUseCase struct {
    repo UserRepository
}
```

Ya sabemos que el caso de uso solo necesita `Save`, pero ahora también depende de:

* `Delete`
* `CountActiveUsers`
* `GenerateReport`

Esas funciones no son usadas por este caso de uso, y sin embargo depende de que todas estén implementadas solo para satisfacer el contrato. Eso es exactamente lo que ISP intenta prevenir.

---

## ¿Qué problemas aparecen con este enfoque?

1. Las interfaces crecen sin control.
2. Los mocks se vuelven complejos y difíciles de mantener.
3. Los cambios en un método afectan a clientes que no deberían verse afectados.
4. Los métodos se implementan solo para satisfacer el contrato.
5. Terminas con el clásico `panic("not implemented")`.

Estas son señales claras de una violación de ISP.

---

## ¿Cómo aplicamos ISP en la práctica?

Vamos a segregar responsabilidades:

```go
// Persistence interface
type UserSaver interface {
    Save(user User) error
}

// Query interface
type UserFinder interface {
    FindByID(id string) (User, error)
}

// Metrics interface
type UserCounter interface {
    CountActiveUsers() (int, error)
}
```

De esta forma, las responsabilidades quedan separadas y cada caso de uso depende solo de lo que realmente necesita:

```go
type CreateUserUseCase struct {
    saver UserSaver
}
```

Ahora obtenemos:

* menor acoplamiento
* tests más simples
* mocks más pequeños y claros
* cambios aislados
* código más cohesivo

---

## En Go, ISP es casi natural

Aquí hay un punto interesante: en Go, **el consumidor define la interfaz**.

Eso favorece naturalmente a ISP.

Ejemplo clásico de la biblioteca estándar:

```go
type Reader interface {
    Read(p []byte) (n int, err error)
}
```

* pequeña
* específica
* fácil de componer

La filosofía de Go fomenta interfaces pequeñas y enfocadas, lo que hace que ISP sea bastante orgánico en el ecosistema.

---

## Go Playground

Puedes ver un ejemplo completo y funcional en Go Playground:

[https://go.dev/play/p/FrRi7U2KwuE](https://go.dev/play/p/FrRi7U2KwuE)

Fíjate en que `CreateUserUseCase` ni siquiera sabe que existen métodos como `Delete`, `GenerateReport` o `CountActiveUsers`. Depende exclusivamente de lo que necesita.

Eso es ISP en la práctica.

---

## ¿Y si aparece una nueva "entidad"?

Una pregunta común al aplicar ISP es:

> "Si ahora necesito una nueva entidad, ¿debería crear otra interfaz separada?"

La respuesta es: **depende de quién esté consumiendo la interfaz**.

ISP no se trata del número de métodos.
Se trata de evitar que un cliente dependa de comportamientos que no usa.

---

### Escenario 1 — Admin es solo un tipo de User

Si "Admin" es solo un `User` con un rol diferente, nada estructural cambia.

Puedes seguir usando una interfaz pequeña:

```go
type UserSaver interface {
    Save(user User) error
}
```

Y el caso de uso:

```go
type CreateAdminUseCase struct {
    saver UserSaver
}
```

ISP se respeta porque el caso de uso depende solo de lo que necesita.

---

### Escenario 2 — Admin tiene nuevos comportamientos

Ahora imagina que los admins pueden:

* suspender usuarios
* generar reportes
* listar todos los usuarios

Un error común es crear una interfaz enorme basada en la entidad:

```go
type AdminRepository interface {
    Save(user User) error
    FindByID(id string) (User, error)
    Delete(id string) error
    CountActiveUsers() (int, error)
    GenerateReport() ([]byte, error)
    SuspendUser(id string) error
}
```

Eso no está automáticamente mal.

La violación ocurre cuando un caso de uso depende de toda la interfaz pero solo usa un método.

Ejemplo:

```go
type SuspendUserUseCase struct {
    repo AdminRepository
}
```

Si solo usa `SuspendUser`, entonces está dependiendo de métodos que no usa.

---

## El enfoque idiomático de Go

En Go, es más común definir interfaces basadas en el consumo:

```go
type UserSuspender interface {
    SuspendUser(id string) error
}
```

Y el caso de uso:

```go
type SuspendUserUseCase struct {
    suspender UserSuspender
}
```

Ahora la interfaz es pequeña, específica y está alineada con lo que el cliente realmente necesita.

---

## Conclusión

No crees una nueva interfaz solo porque apareció un nuevo "tipo" de usuario.

Crea una nueva interfaz cuando un cliente específico requiera un nuevo conjunto de comportamientos.

ISP está orientado al consumidor, no a la entidad.

* Las interfaces grandes son un mal olor arquitectónico.
* Prefiere interfaces pequeñas y específicas.
* El consumidor define la interfaz.
* Si estás escribiendo `panic("not implemented")`, probablemente violaste ISP.
* En Go, aplicar ISP suele ser el camino natural.

---

## Referencias

* [Wikipedia](https://en.wikipedia.org/wiki/Interface_segregation_principle)
* [Blog Schembri](https://schembri.me/solid-interface-segregation-principle-isp/)
* [Blog Clean Coder](https://blog.cleancoder.com/uncle-bob/2020/10/18/Solid-Relevance.html)
