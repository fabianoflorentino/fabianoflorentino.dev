---
date: '2026-02-10T23:29:58Z'
draft: false
title: 'Principio de Sustitución de Liskov'
translationKey: liskov_substitution_principle
tags: [post, go, architecture, solid, lsp]
series: SOLID
image: /images/LSP.png
---

Este post es la parte 3 de una serie sobre SOLID. Sigue los demás artículos a través de la etiqueta [/solid](/es/tags/solid/).

> *"Si q(x) es una propiedad demostrable sobre los objetos x de tipo T, entonces q(y) debería ser verdadera para los objetos y de tipo S donde S es un subtipo de T."*
> — Barbara Liskov

Traduciendo eso a algo práctico:

**si sustituyo una implementación por otra, el sistema debería seguir funcionando igual.**

Si el cambio rompe algo inesperadamente, tenemos un problema.

---

## Resumen rápido

En el post sobre **SRP**, organizamos responsabilidades.

En **OCP**, aprendimos a extender el sistema sin modificar constantemente el código existente.

Creamos esta interfaz:

```go
type Formatter interface {
    Format(SystemReport) ([]byte, error)
}
```

Y el `ReportHandler` depende solo de ella:

```go
type ReportHandler struct {
    UseCase   *GenerateReportUseCase
    Formatter Formatter
}
```

Así podemos cambiar JSON por XML sin tocar el handler.

Hasta aquí, todo bien.

Pero ahora entra LSP.

---

## El problema no es compilar

Imagina que tenemos estas implementaciones:

```go
type JSONFormatter struct{}

func (f *JSONFormatter) Format(report SystemReport) ([]byte, error) {
    return json.Marshal(report)
}
```

```go
type XMLFormatter struct{}

func (x *XMLFormatter) Format(report SystemReport) ([]byte, error) {
    return xml.Marshal(report)
}
```

Ambas hacen exactamente lo que prometen: formatear el reporte.

Ahora alguien decide crear esto:

```go
type StrictJSONFormatter struct{}

func (f *StrictJSONFormatter) Format(report SystemReport) ([]byte, error) {
    if report.Errors > 0 {
        return nil, errors.New("cannot generate report with errors")
    }

    return json.Marshal(report)
}
```

¿Compila? Sí.
¿Implementa la interfaz? Sí.
¿Rompe OCP? No.

Pero... rompe LSP.

---

### Go Playground

Implementación de ejemplo: [https://go.dev/play/p/LSUAutSGy2n](https://go.dev/play/p/LSUAutSGy2n)

---

## ¿Por qué?

Cualquiera que use `Formatter` espera algo simple:

> "Te doy un `SystemReport` y tú me lo devuelves formateado."

Eso es todo.

Pero `StrictJSONFormatter` decidió incorporar una regla de negocio.

Ahora, dependiendo de qué implementación se elija, el sistema puede empezar a fallar.

Y nadie que use la interfaz fue avisado de eso.

La sustitución ya no es segura.

Eso es exactamente lo que LSP intenta prevenir.

---

## ¿Podría tener sentido la regla?

Quizá.

Quizá realmente no deberíamos generar reportes cuando hay errores.

Pero esa decisión debería vivir en:

* `ReportService`
* o el `UseCase`

No en `Formatter`.

Cuando una implementación empieza a hacer más de lo que la abstracción prometió, rompe la confianza en el contrato.

---

## LSP se trata de confianza

SRP organiza.
OCP habilita el crecimiento.
LSP asegura que el crecimiento no se convierta en caos.

Si cada nueva implementación requiere un manejo especial, la abstracción dejó de ser una abstracción.

---

## En Go esto se vuelve aún más sutil

Como las interfaces son implícitas, cualquier tipo puede "encajar".

Pero encajar en una firma no significa respetar el comportamiento esperado.

Así que, cuando diseñas una interfaz, vale la pena preguntar:

> Si mañana sustituyo esta implementación, ¿el resto del sistema seguirá bien?

Si la respuesta es "depende", algo anda mal.

---

## Conclusión

LSP no se trata de herencia.
Se trata de mantener la promesa de tu abstracción.

Si sustituir implementaciones cambia el comportamiento esperado del sistema, el contrato no estaba bien definido.

Y cuando el contrato no es confiable:

* OCP pierde poder
* SRP empieza a filtrarse
* la arquitectura se vuelve frágil

En el próximo post hablaremos del **Principio de Segregación de Interfaces (ISP)**, que en Go suele aparecer casi de forma natural cuando empezamos a diseñar interfaces más pequeñas y claras.

---

## Referencias

* [Wikipedia](https://en.wikipedia.org/wiki/Liskov_substitution_principle)
* [Barbara Liskov](https://en.wikipedia.org/wiki/Barbara_Liskov)
* [Blog Clean Coder](https://blog.cleancoder.com/uncle-bob/2020/10/18/Solid-Relevance.html)
* [Blog Schembri](https://schembri.me/solid-liskov-substitution-principle-lsp/)
