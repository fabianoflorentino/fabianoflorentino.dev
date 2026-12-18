---
date: '2026-01-31T02:52:52-03:00'
draft: false
title: 'SOLID en Go: ¿principio o dogma?'
translationKey: solid_em_go_principio_ou_dogma
tags: [post, go, architecture, solid]
series: SOLID
image: /images/SOLID.png
---

¿Te suena familiar?

**"Go no es orientado a objetos"** o **"SOLID es cosa de Java / C#"**...

Si has escuchado esto en revisiones de código, hilos de Twitter o incluso dentro de tu equipo, no estás solo.

Estas afirmaciones no son del todo falsas, pero tampoco cuentan toda la historia. Hay otras formas de entender y aplicar SOLID en lenguajes que no siguen el modelo clásico de orientación a objetos.

Vamos a profundizar.

## ¿Tiene sentido SOLID en Go?

La respuesta corta es: **sí**, siempre que entiendas SOLID como **principios de diseño**, no como patrones de implementación.

En Go, SOLID no aparece como jerarquías complejas o abstracciones profundas, sino como decisiones de diseño simples e intencionales.

---

[SOLID](http://butunclebob.com/ArticleS.UncleBob.PrinciplesOfOod) es un acrónimo de cinco principios de diseño de software propuestos por [Robert C. Martin](http://cleancoder.com/products) (Uncle Bob). Fueron popularizados en un contexto fuertemente orientado a objetos, centrado en clases, herencia y polimorfismo explícito.

Los principios son:

* **Principio de Responsabilidad Única (SRP)**
* **Principio de Abierto/Cerrado (OCP)**
* **Principio de Sustitución de Liskov (LSP)**
* **Principio de Segregación de Interfaces (ISP)**
* **Principio de Inversión de Dependencias (DIP)**

Nada de esto es incompatible con Go. Lo que cambia es *cómo* se manifiestan estos principios.

Entonces... si Go no es OOP clásico, ¿por qué hablar de SOLID?

## Go no es OOP clásico, y eso es intencional

Go no tiene herencia, ni clases, y evita jerarquías profundas. En su lugar, el lenguaje fomenta:

* **Composición sobre herencia**
* **Interfaces implícitas**
* **Structs simples**
* **Funciones como ciudadanos de primera clase**

Estas características cambian fundamentalmente cómo se aplica SOLID.

El punto principal no es copiar soluciones de otros lenguajes, sino entender **qué problema intenta resolver cada principio** y cómo lo resolvemos de forma idiomática en Go.

## Es un error escribir Go como si fuera OOP clásico

El error más común al intentar aplicar SOLID en Go es crear abstracciones antes de que exista un problema real.

### Ejemplo común

```go
type UserService interface {
  CreateUser(name string) error
}
```

Crear interfaces "por si acaso" rara vez ayuda en Go. Sin múltiples implementaciones concretas o una razón clara para desacoplar, la abstracción solo añade complejidad e indirección.

En Go, **las interfaces deberían surgir del uso**, no de una intención futura.

---

## Entonces... ¿por qué SOLID en Go?

Porque, cuando se aplican adecuadamente, los principios te ayudan a escribir código más simple, más testeable y más fácil de mantener.

### 1. Las interfaces pequeñas son naturales en Go

```go
type Reader interface {
  Read(p []byte) (n int, err error)
}
```

Este tipo de interfaz no se creó para "seguir SOLID", pero acaba reflejando perfectamente el **Principio de Segregación de Interfaces (ISP)**: contratos pequeños y enfocados, fáciles de implementar.

### 2. La composición resuelve más que la herencia

La composición en Go se alinea de forma natural con varios principios:

* **SRP**, manteniendo las responsabilidades bien definidas
* **OCP**, permitiendo la extensión a través de la composición
* **DIP**, dependiendo de comportamientos y no de implementaciones concretas

Ayuda a evitar jerarquías frágiles y efectos secundarios difíciles de predecir, incluso sin herencia.

### 3. Dependencias explícitas

En Go, las dependencias suelen pasarse directamente:

```go
func NewService(repo Repository) *Service {
  return &Service{repo: repo}
}
```

Esto hace el código más fácil de leer, simplifica los tests y deja claro de qué depende realmente cada componente.

---

## SOLID en Go se trata más de límites que de patrones

En Go, aplicar SOLID se trata más de:

* definir límites de responsabilidad claros
* proteger contratos simples y explícitos
* reducir el acoplamiento entre paquetes
* facilitar los tests y los cambios

...y menos de:

* construir árboles de abstracción
* anticipar extensiones que quizá nunca ocurran
* añadir complejidad sin beneficio real

## ¿Y cuándo no tiene sentido SOLID?

En código pequeño y estable, con una única implementación concreta, las abstracciones extra rara vez ayudan.

Go a menudo prefiere la **simplicidad práctica** sobre la elegancia teórica.

## Próximos pasos

En los próximos posts exploraremos cada principio SOLID usando Go como lenguaje de ejemplo:

* dónde tiene sentido
* dónde no lo tiene
* cómo aplicarlo de forma idiomática

## Conclusión

SOLID en Go no es una receta lista para usar, es un conjunto de [heurísticas](https://en.wikipedia.org/wiki/Heuristic).

Cuando se aplica con moderación, te ayuda a escribir código:

* más testeable
* más legible
* más resiliente al cambio
* más fácil de mantener

Cuando se aplica sin una necesidad real, solo añade complejidad innecesaria.

En Go, SOLID no es un conjunto de reglas, es un filtro para tomar mejores decisiones de diseño.

Nos vemos en el próximo post.

## Referencias

* [But Uncle Bob](http://butunclebob.com/ArticleS.UncleBob.PrinciplesOfOod)
* [Aprenda Golang](https://aprendagolang.com.br/o-que-e-solid/)
* [Wikipedia](https://pt.wikipedia.org/wiki/SOLID)
* [Blog Clean Coder](https://blog.cleancoder.com/uncle-bob/2020/10/18/Solid-Relevance.html)
