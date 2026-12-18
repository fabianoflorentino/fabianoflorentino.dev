---
date: '2026-04-15T01:13:45Z'
draft: false
title: 'Interfaces en Go: simples, poderosas y a veces traicioneras'
description: 'Una introducción rápida y didáctica a las interfaces en Go: qué son, cuándo usarlas y cómo evitar las trampas comunes.'
translationKey: interfaces-go-simples-poderosas-e-as-vezes-traicoeiras
tags: [post, go, architecture, backend, best-practices]
image: /images/go-interface.png
---

## Introducción

Si vienes de lenguajes como Java o C#, probablemente esperes que las interfaces sean explícitas, verbosas y estén fuertemente acopladas a jerarquías de clases.

En Go es exactamente lo contrario.

Las interfaces son simples, implícitas y extremadamente poderosas, pero también esconden algunas particularidades que pueden generar complejidad prematura y sobreingeniería innecesaria.

Entonces, ¿cuál es el camino para usar interfaces de forma eficaz en Go?

* entender el concepto de interfaz e implementación implícita
* mantener las interfaces pequeñas y enfocadas
* usar interfaces para desacoplar capas, no para construir jerarquías complejas

---

## TL;DR

* Las interfaces en Go describen comportamiento (métodos), no estructura.
* Prefiere interfaces pequeñas (1–3 métodos) y defínelas en el lado que las consume.
* No extraigas interfaces hasta tener dos implementaciones o una necesidad clara de testing/abstracción.
* Vigila los receptores (valor vs puntero) y las interfaces que contienen punteros nil.
* Usa `any` con moderación — prefiere contratos explícitos.

---

## ¿Qué es una interfaz?

Una interfaz en Go define un conjunto de comportamientos. Está compuesta por uno o más métodos pero no tiene implementación. Ayuda a crear contratos de comportamiento entre distintas partes del código sin acoplamiento directo.

```go
type Reader interface {
    Read(p []byte) (n int, err error)
}
```

Cualquier tipo que implemente este método satisface automáticamente esta interfaz. Sin palabras clave especiales, esta es la "magia de las interfaces en Go": la implementación es implícita.

---

## Implementación implícita

```go
type File struct{}

func (f File) Read(p []byte) (int, error) {
    return 0, nil
}
```

Aquí, `File` ya implementa `Reader` — incluso sin ninguna declaración. Este modelo reduce el acoplamiento y permite código más flexible. Pero puede resultar confuso si no se usa con cuidado, especialmente para personas acostumbradas a lenguajes más declarativos.

Cuidado: **no crees interfaces demasiado pronto**. Empieza con tipos concretos y extrae interfaces solo cuando haya una necesidad real de abstracción.

---

## Las interfaces no tienen alcance de paquete

Una de las características más poderosas de las interfaces de Go es que no pertenecen al paquete donde se definen.

Cualquier tipo, en cualquier paquete del proyecto o incluso de módulos externos, puede satisfacer una interfaz — siempre que tenga exactamente el conjunto de métodos requerido.

```go
// io package (standard lib)
type Reader interface {
    Read(p []byte) (n int, err error)
}
```

```go
// your package, anywhere in your project
type MyReader struct{}

func (m MyReader) Read(p []byte) (int, error) {
    return 0, nil
}
```

`MyReader` satisface `io.Reader` sin ninguna declaración explícita.

**Nota: la firma debe coincidir exactamente con `io.Reader`.**

El mismo nombre de método no es suficiente. Si defines:

```go
func (m MyReader) Read(s string) (string, error) { ... }
```

Ese método **no** satisface `io.Reader`. Nombre + parámetros + tipos de retorno deben coincidir con el contrato de la interfaz.

### Excepción: métodos no exportados

Si una interfaz contiene un método no exportado (en minúscula), solo los tipos del mismo paquete pueden implementarla. Esta técnica se llama "interfaz sellada" y se usa para restringir deliberadamente quién puede satisfacer esa interfaz.

```go
// Example of a "sealed" interface:
// only types in the same package can implement the interface because
// it requires an unexported method.
package repo

type sealed interface { // illustrative name; normally the interface is exported but contains an unexported method
    doInternal()
}

type impl struct{}

func (impl) doInternal() {}

// impl implements sealed only inside package repo
```

---

## Interfaces pequeñas

Una buena práctica en Go es mantener las interfaces lo más pequeñas posible. Las interfaces con muchos métodos son más difíciles de mantener; aumentan el riesgo de acoplamiento innecesario y pueden causar más problemas que una solución simple y robusta.

```go
type Writer interface {
    Write(p []byte) (n int, err error)
}
```

Las interfaces pequeñas son más fáciles de implementar, probar y reutilizar. Puedes componer interfaces más grandes cuando sea necesario:

```go
type ReadWriter interface {
    Reader
    Writer
}
```

---

## Usando interfaces

El punto principal de una interfaz aparece cuando una función no necesita conocer el tipo concreto, solo el comportamiento.

En este ejemplo, `Process` no necesita saber si los datos vienen de un archivo, una conexión de red o un buffer en memoria. Solo necesita algo que pueda leer.

```go
package main

import (
    "bytes"
    "fmt"
    "io"
)

// Process accepts an io.Reader — anything that implements Read([]byte) (int, error)
func Process(r io.Reader) error {
    buf := make([]byte, 1024)
    n, err := r.Read(buf)
    if err != nil && err != io.EOF {
        return fmt.Errorf("error reading: %w", err)
    }

    fmt.Println("bytes read:", n)
    return nil
}

func main() {
    // simple example: use an in-memory buffer as the source
    r := bytes.NewBufferString("example")
    _ = Process(r)
}
```

Esta es la ganancia práctica: la función está desacoplada de la implementación concreta. En lugar de depender de un tipo específico como `File`, depende solo del contrato `Reader`.

Patrón seguro para empezar:

* piensa primero en el comportamiento que la función necesita
* acepta la interfaz como parámetro
* llama al método
* maneja los errores explícitamente

Ahora cualquier tipo que implemente `Read` puede usarse:

* archivos
* conexiones de red
* buffers en memoria
* mocks en tests

---

## Punteros vs valores

Una pregunta común para quienes llegan a las interfaces de Go es: ¿cuándo satisface un tipo la interfaz? Depende de cómo esté declarado el método — receptor de valor o receptor de puntero.

```go
package main

import "fmt"

// Struct with method defined with pointer receiver
type Service struct{}

// Method with pointer receiver
func (s *Service) Do() { fmt.Println("pointer Do") }

// Interface that expects a Do method
type Executor interface {
    Do()
}

func main() {
    // this works: *Service has Do in its method set
    var d Executor = &Service{}
    d.Do()

    // this DOES NOT compile (uncomment to see the error):
    // var d2 Executor = Service{} // compile error: Service does not implement Executor (Do method has pointer receiver)
}
```

Regla práctica:

* si el método tiene receptor de valor, tanto el valor como el puntero pueden satisfacer la interfaz
* si el método tiene receptor de puntero, solo el puntero satisface la interfaz

---

## El problema del nil en las interfaces

```go
var s *Service = nil
var d Executor = s

fmt.Println(d == nil) // false
```

Esto ocurre porque una interfaz en Go está compuesta por:

* un tipo
* un valor

Incluso si el valor es nil, el tipo sigue existiendo.

Cómo evitar este problema en código real:

* evita devolver un puntero nil como interfaz
* si el valor no existe, devuelve nil directamente

```go
// Example of a function that correctly returns nil when there is no implementation
func NewExecutor(s *Service) Executor {
    if s == nil {
        return nil
    }

    return s
}
```

---

## La interfaz vacía (any)

`any` es un alias de `interface{}` — la interfaz sin métodos. Eso significa que cualquier tipo en Go satisface esta interfaz. Aunque es flexible, usar `any` debe hacerse con cuidado porque pierdes la seguridad de tipos y la claridad del contrato.

```go
var x any = 10
x = "now a string"
x = struct{ Name string }{"Go"}
```

Es útil en situaciones específicas donde el tipo concreto no puede conocerse en tiempo de compilación:

* estructuras heterogéneas: `map[string]any` para datos con tipos variados (p. ej. JSON deserializado)
* funciones que aceptan cualquier tipo por diseño: `fmt.Println`, `fmt.Sprintf`
* implementaciones de contenedores genéricos antes de la llegada de los genéricos

**Precauciones al usar `any`:**

* renuncias a la verificación de tipos en tiempo de compilación — los errores aparecen solo en tiempo de ejecución
* para usar el valor debes hacer una aserción de tipo, que puede entrar en pánico si se hace sin verificar
* el código se vuelve más difícil de entender y mantener porque el contrato de tipo desaparece
* puede fomentar la sobreingeniería: si usas `any` en muchos lugares, a menudo es señal de que se eligió la abstracción equivocada

Prefiere interfaces con comportamiento definido. Usa `any` como último recurso.

---

## Aserción de tipo

Cuando recibes un valor de tipo `any` (o una interfaz más genérica) y necesitas el tipo concreto, usa una aserción de tipo. Prefiere siempre la forma que devuelve el segundo valor (`ok`) para evitar pánicos:

```go
package main

import "fmt"

func main() {
    var x any = 10

    // safe assertion
    v, ok := x.(int)
    if ok {
        fmt.Println("int", v)
    } else {
        fmt.Println("not int")
    }
}
```

Usa la aserción de tipo cuando tengas confianza sobre el tipo esperado o cuando tengas una alternativa segura.

---

## Type switch

Si necesitas manejar varios tipos posibles provenientes de una interfaz, usa un type switch. Es más limpio y seguro que múltiples aserciones:

```go
package main

import "fmt"

func printAny(x any) {
    switch v := x.(type) {
    case int:
        fmt.Println("int", v)
    case string:
        fmt.Println("string", v)
    default:
        fmt.Printf("other type: %T\n", v)
    }
}

func main() {
    printAny(10)
    printAny("text")
    printAny(3.14)
}
```

---

## Go no tiene override

Go no tiene herencia en el sentido de Java o C#. Lo que Go ofrece es **embedding** (composición): un tipo puede incluir a otro. El método del tipo externo oculta el método del tipo embebido (*method shadowing*), pero ambos siguen siendo accesibles:

```go
type Base struct{}

func (b Base) Hello() string { return "base" }

type Child struct {
    Base
}

func (c Child) Hello() string { return "child" }
```

```go
c := Child{}
fmt.Println(c.Hello())       // "child" — method of the concrete type
fmt.Println(c.Base.Hello())  // "base"  — still accessible directly
```

Esto es diferente del override porque no hay polimorfismo automático por jerarquía. El comportamiento se resuelve por el tipo estático, no dinámicamente.

El polimorfismo en Go es exclusivamente a través de interfaces:

```go
type Greeter interface {
    Hello() string
}

func Print(g Greeter) {
    fmt.Println(g.Hello())
}

Print(Base{})  // "base"
Print(Child{}) // "child"
```

`Base` y `Child` son tipos independientes que satisfacen la misma interfaz — sin herencia, sin override.

---

## Interfaces vs Genéricos

Con la llegada de los genéricos a Go, surgió una pregunta común: ¿cuándo usar cada uno?

Usa interfaces cuando:

* quieras abstraer comportamiento
* necesites desacoplar capas (p. ej. arquitectura hexagonal)

Usa genéricos cuando:

* quieras reutilizar algoritmos
* necesites seguridad de tipos en tiempo de compilación

---

## Interfaces en la práctica (Arquitectura Hexagonal)

Las interfaces son ideales para representar puertos:

```go
type UserRepository interface {
    Save(user User) error
}
```

La implementación concreta puede variar (Postgres, memoria, etc.), pero el dominio no necesita saberlo.

Regla importante:

> Define las interfaces en el lado que las consume, no en el lado que las implementa.

### Ejemplo de test con un fake

```go
// Note: package path and types are illustrative; adapt `yourapp/service` and service.User to your project.
package service_test

import (
    "testing"
    "yourapp/service"
)

type fakeRepo struct{ saved []service.User }

func (f *fakeRepo) Save(u service.User) error {
    f.saved = append(f.saved, u)
    return nil
}

func TestCreateUser(t *testing.T) {
    repo := &fakeRepo{}
    svc := service.NewUserService(repo) // accepts UserRepository interface

    if err := svc.Create(service.User{ID: "1", Name: "A"}); err != nil {
        t.Fatal(err)
    }

    if len(repo.saved) != 1 {
        t.Fatalf("expected 1 saved user, got %d", len(repo.saved))
    }
}
```

---

## Cuándo NO usar interfaces

Algunas situaciones donde las interfaces traen más costo que beneficio:

* Tienes una única implementación y no planeas variarla — no extraigas una interfaz todavía.
* Usar `any` como sustituto de un diseño tipado solo por conveniencia.
* Extraer una interfaz enorme (10+ métodos) en lugar de componer interfaces pequeñas.

En estos casos, empieza con tipos concretos y extrae abstracciones cuando aparezca una necesidad real.

---

## Error común: sobreingeniería

Evita crear interfaces demasiado pronto:

```go
type UserService interface {
    Create()
    Update()
    Delete()
}
```

Si solo tienes una implementación, probablemente todavía no necesitas la interfaz.

Empieza simple y extrae después.

---

## Conclusión

Las interfaces en Go son una herramienta poderosa — precisamente porque son simples.

Cuando se usan bien, te permiten construir sistemas desacoplados, testeables y fáciles de evolucionar.

Pero el secreto es el equilibrio:

* interfaces pequeñas
* créalas en el momento adecuado
* enfócate en el comportamiento, no en la estructura

Lista de verificación rápida para usar interfaces correctamente:

* empieza con el comportamiento necesario
* define la interfaz en el lado que consume
* mantén pocos métodos
* maneja los errores en ejemplos y en código real
* cuidado con el nil tipado (interfaces que contienen punteros nil)

---

Si quieres profundizar, en el próximo post podemos explorar:

* cómo funcionan las interfaces internamente (itab, puntero gordo)
* impacto en el rendimiento
* patrones avanzados (decoradores, middleware, uso real de io.Reader)

---

## Recursos y lectura recomendada

* Go blog - Interfaces: https://research.swtch.com/interfaces
* Spec (Method sets): https://go.dev/ref/spec#Method_sets
* Paquete io.Reader: https://pkg.go.dev/io#Reader
* FAQ sobre interfaces nil: https://go.dev/doc/faq#nil_error
