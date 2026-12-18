---
date: '2026-03-02T21:13:45Z'
draft: false
title: 'KISS, YAGNI y DRY en Go: cuándo simplificar, cuándo postergar y cuándo abstraer'
translationKey: kiss-yagni-dry-em-go
tags: [post, go, architecture, design, principles, kiss, yagni, dry]
image: /images/kiss-yagni-dry-go.png
---

## KISS, YAGNI y DRY en Go

Así como SOLID organiza principios orientados al diseño de objetos, **KISS, YAGNI y DRY ayudan a guiar las decisiones arquitectónicas del día a día**.

No definen estructura por sí mismos. Ayudan a guiar la mentalidad y la toma de decisiones.

En este post, comparto lo que he estado aprendiendo sobre buenas prácticas de diseño y arquitectura, especialmente en Go.

En Go —un lenguaje diseñado para la simplicidad, la claridad y la composición— estos principios se vuelven más evidentes en la práctica.

Aquí, el objetivo es explorar juntos:

* El origen conceptual de estos principios
* Un mapa rápido de decisiones para el trabajo diario
* Ejemplos prácticos en Go
* Señales de madurez y de advertencia
* Trade-offs reales

---

## Mapa rápido de decisiones

Antes de los ejemplos, aquí tienes un resumen que puedes usar día a día:

|Principio|Pregunta clave|Objetivo práctico|Anti-patrón común|
|---|---|---|---|
|**KISS**|¿Hay una forma más simple de resolver esto?|Reducir la complejidad accidental|Capas "pass-through"|
|**YAGNI**|¿Esto resuelve un problema real hoy?|Evitar inversión prematura|Extensibilidad hipotética|
|**DRY**|¿Se repite la misma regla de dominio?|Preservar la consistencia|Abstracción genérica demasiado pronto|

Recuerda que estos principios no son reglas rígidas, sino guías para la reflexión. El contexto siempre importa.

> **KISS simplifica la estructura. YAGNI protege el tiempo. DRY protege el conocimiento.**

---

## Contexto histórico

### KISS — "Keep It Simple, Stupid"

El principio KISS surgió en la ingeniería militar en los años 1960, asociado al diseño de sistemas de la Marina de EE. UU. ([fuente](https://en.wikipedia.org/wiki/KISS_principle)).

La idea central era simple:

> Los sistemas simples fallan menos.

En ingeniería de software, esto significa reducir la complejidad innecesaria.

---

### YAGNI — "You Aren't Gonna Need It"

YAGNI ganó fuerza dentro del movimiento de Programación Extrema (XP) en los años 1990 ([fuente](https://martinfowler.com/bliki/Yagni.html)).

La propuesta era directa:

> No implementes hoy lo que aún no es un requisito real.

La anticipación excesiva crea desperdicio.

---

### DRY — "Don't Repeat Yourself"

DRY fue formalizado en *The Pragmatic Programmer* ([fuente](https://pragprog.com/titles/tpp20/the-pragmatic-programmer-20th-anniversary-edition/)).

Su definición más precisa es:

> Cada pieza de conocimiento debe tener una representación única e inequívoca dentro de un sistema.

No se trata de repetir código. Se trata de repetir reglas de negocio.

---

## El problema: complejidad accidental

La arquitectura se trata de trade-offs, y esto se vuelve más claro con la práctica.

Cuando exageramos con la abstracción, normalmente pagamos con:

* demasiados tipos
* indirección innecesaria
* debugging más difícil
* onboarding más lento

Go fue diseñado para reducir la fricción estructural. Cuando ignoramos esto, terminamos creando **complejidad accidental**.

---

## KISS — Keep It Simple, Stupid

Si dos soluciones resuelven el mismo problema, la más simple suele ser la mejor elección.

### Ejemplo con complejidad innecesaria

```go
// Generic repository, designed for multiple data sources
type UserRepository interface {
    FindByID(id string) (User, error)
}

// Current implementation, with no real variations
type UserService interface {
    GetUser(id string) (User, error)
}

// Concrete implementation that only forwards the call
type userService struct {
    repository UserRepository
}

// Today there is only one real implementation, but we already created interface and struct
func NewUserService(repository UserRepository) UserService {
    return &userService{repository: repository}
}

// Method that only forwards the call, with no additional logic
func (service *userService) GetUser(id string) (User, error) {
    return service.repository.FindByID(id)
}
```

Esto es una *arquitectura pass-through*: múltiples tipos solo reenviando llamadas.

### Versión más simple

```go
// Direct implementation, without unnecessary abstraction
type UserRepository struct{}

// Today there is only one real implementation, without a generic interface
func (repository *UserRepository) FindByID(id string) (User, error) {
    // ...query...
    return User{}, nil
}

// Direct service, without generic interface
type UserService struct {
    repository *UserRepository
}

// Direct constructor, without forwarding indirection
func NewUserService(repository *UserRepository) *UserService {
    return &UserService{repository: repository}
}

// Direct method, no extra logic
func (service *UserService) GetUser(id string) (User, error) {
    return service.repository.FindByID(id)
}
```

Menos indirección, misma funcionalidad.

### ¿Cuándo deberías usar una interfaz?

* Múltiples implementaciones reales hoy
* Frontera externa (infraestructura, SDK, integración)
* Aislamiento explícito para tests

### Señales de advertencia (KISS)

* Navegas a través de 3 o más tipos para encontrar una regla trivial
* Un cambio simple requiere tocar demasiados archivos

### Señales de madurez (KISS)

* El flujo principal puede explicarse en pocos pasos
* La lectura revela la intención antes que los detalles técnicos

### Trade-off (KISS)

KISS ayuda cuando reduce el acoplamiento accidental, pero perjudica cuando se convierte en una simplificación ingenua e ignora requisitos reales (observabilidad, seguridad, aislamiento de infraestructura).

---

## YAGNI — You Aren't Gonna Need It

Una lección recurrente: no construyas soluciones para problemas que todavía no existen.

### Ejemplo de abstracción prematura

```go
// Pricing strategy, anticipating future variations
type PriceStrategy interface {
    Calculate(base float64) float64
}

// Current implementation, with no real variations
type DefaultPriceStrategy struct{}

// Today there is only one pricing behavior, but we already created interface and struct
func (DefaultPriceStrategy) Calculate(base float64) float64 {
    return base
}

// Imagining a future variation, but with no concrete scenario
type BlackFridayStrategy struct{}

// Hypothetical implementation, with no evidence of real need
func (BlackFridayStrategy) Calculate(base float64) float64 {
    return base * 0.7
}
```

Si hoy solo hay un comportamiento real, esta estructura puede ser prematura.

### Versión más pragmática

```go
// Direct implementation, without anticipatory abstraction
func CalculatePrice(base float64) float64 {
    return base
}
```

Cuando aparezca una segunda variación real y estable, entonces extraer una estrategia puede tener sentido.

### Señales de advertencia (YAGNI)

* "Preparémonos para el futuro" sin un escenario concreto
* Muchos puntos de extensión hipotéticos, pero sin uso real

### Señales de madurez (YAGNI)

* El código evoluciona en iteraciones pequeñas
* Las extensiones surgen de requisitos observados

### Trade-off (YAGNI)

YAGNI evita el desperdicio. Mal aplicado, puede convertirse en miopía: ignorar requisitos ya señalados por el negocio o por contratos externos.

---

## DRY — Don't Repeat Yourself

DRY no es "nunca repetir líneas"; es evitar la duplicación de la misma regla de dominio en lugares diferentes.

### Ejemplo con regla duplicada

```go
// Password validation rule, repeated in two places
func CreateUser(input CreateUserInput) error {
    if len(input.Password) < 8 {
        return errors.New("password must be at least 8 characters")
    }
    // ...creation...
    return nil
}

// Same rule repeated in another context
func ResetPassword(input ResetPasswordInput) error {
    if len(input.Password) < 8 {
        return errors.New("password must be at least 8 characters")
    }
    // ...reset...
    return nil
}
```

La regla de dominio está duplicada.

### Versión con regla centralizada

```go
// Centralized function to validate password
func ValidatePassword(password string) error {
    if len(password) < 8 {
        return errors.New("password must be at least 8 characters")
    }
    return nil
}

// Password validation using centralized function
func CreateUser(input CreateUserInput) error {
    if err := ValidatePassword(input.Password); err != nil {
        return err
    }
    // ...creation...
    return nil
}

// Same rule reused without duplication
func ResetPassword(input ResetPasswordInput) error {
    if err := ValidatePassword(input.Password); err != nil {
        return err
    }
    // ...reset...
    return nil
}
```

Ahora la regla tiene un único punto de mantenimiento.

### Señales de advertencia (DRY)

* La misma regla copiada entre handlers, servicios y jobs
* Un bug corregido en un lugar pero olvidado en otro

### Señales de madurez (DRY)

* Las reglas centrales viven en funciones/módulos cohesivos
* Los nombres reflejan la intención del dominio, no el detalle técnico

### Trade-off (DRY)

DRY preserva la consistencia; aplicado demasiado pronto, puede crear malas abstracciones genéricas y aumentar el acoplamiento entre contextos que deberían permanecer separados.

---

## Cómo equilibrar KISS, YAGNI y DRY en el trabajo diario

¿Cómo podemos aplicar estos principios en la práctica sin caer en dogmas ni trampas de implementación?

1. **Empieza simple (KISS)**
2. **Implementa solo lo que se necesita ahora (YAGNI)**
3. **Cuando una regla realmente se repite, consolídala (DRY)**

Ante la duda, pregunta:

* ¿Esta abstracción elimina complejidad real o solo mueve la complejidad de lugar? ([fuente](https://www.oreilly.com/library/view/a-philosophy-of/9781491924136/))
* ¿Hay evidencia de variación ahora, o es solo una hipótesis? ([fuente](https://martinfowler.com/bliki/Yagni.html))
* ¿Estoy centralizando conocimiento o acoplando preocupaciones diferentes? ([fuente](https://sandimetz.com/blog/2016/1/20/the-wrong-abstraction))

---

## Conclusión

KISS, YAGNI y DRY no compiten entre sí.
Se complementan.

Con el tiempo, el patrón se vuelve más claro:

* **KISS** reduce la complejidad accidental
* **YAGNI** evita la inversión prematura
* **DRY** protege la consistencia del dominio

En Go, estos principios destacan porque el lenguaje favorece la claridad y la composición.
Y en la práctica, el aprendizaje es continuo: menos sobre seguir dogmas, más sobre tomar buenas decisiones de trade-off en el contexto adecuado.

## Referencias

* [KISS Principle - Wikipedia](https://en.wikipedia.org/wiki/KISS_principle)
* [YAGNI - Martin Fowler](https://martinfowler.com/bliki/Yagni.html)
* [DRY - The Pragmatic Programmer](https://pragprog.com/titles/tpp20/the-pragmatic-programmer-20th-anniversary-edition/)
* [A Philosophy of Software Design - O'Reilly](https://www.oreilly.com/library/view/a-philosophy-of/9781491924136/)
* [The Wrong Abstraction - Sandi Metz](https://sandimetz.com/blog/2016/1/20/the-wrong-abstraction/)
