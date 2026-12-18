---
date: '2026-02-03T16:04:33Z'
draft: false
title: 'Principio de Responsabilidad Única (SRP)'
translationKey: single_responsibility_principle
tags: [post, go, architecture, solid, srp]
series: SOLID
image: /images/SRP.png
---

Este post es la parte 1 de una serie sobre SOLID. Sigue los demás artículos a través de la etiqueta [/solid](/es/tags/solid/).

El **Principio de Responsabilidad Única (SRP)**, popularizado por [Robert C. Martin (Uncle Bob)](http://cleancoder.com/products), suena simple en su definición:

> **Una clase debería tener solo una razón para cambiar.**

Simple, ¿verdad?

Sin embargo, en la práctica, SRP a menudo se aplica mal, resultando en:

* demasiados structs "artificiales"
* interfaces sin un propósito claro
* código más complejo que el problema original

En Go, aplicar SRP no significa crear decenas de structs diminutos. Significa asegurar que **cada parte del código tenga una razón única y clara para cambiar**.

> En Go no tienes [clases](https://en.wikipedia.org/wiki/Class_(computer_programming)) como en los lenguajes tradicionales. La estructura más cercana es un `struct`, que se asemeja a una clase en el sentido de que agrupa datos y comportamiento.

---

## Un handler HTTP que hace de todo

Imagina una API REST escrita solo con los módulos integrados de Go (`net/http` y `encoding/json`), con un endpoint que devuelve información del sistema:

```go
func ReportHandler(w http.ResponseWriter, r *http.Request) {
  data := map[string]int{
    "active_users": 120,
    "errors":       3,
  }

  response, err := json.Marshal(data)
  if err != nil {
    return errors.New("failed to build response")
  }

  w.Header().Set("Content-Type", "application/json")
  w.Write(response)
}
```

Este código funciona, pero puede cambiar por **razones diferentes**:

* cambia la **regla de negocio** (nuevos datos, nuevas reglas)
* cambia el **formato de la respuesta** (JSON hoy, XML mañana)
* cambia el **transporte** (HTTP ahora, gRPC después)

Cuando todo está en el mismo lugar, el código termina con múltiples razones para cambiar, exactamente lo que SRP intenta evitar.

---

## Aplicando SRP

Hagamos un pequeño refactor y apliquemos SRP **explícitamente**.

La idea es simple:

* el handler HTTP se encarga **solo del transporte**
* la lógica de negocio queda fuera de `net/http`
* el formateo de la respuesta pasa a ser responsabilidad de otro

Esto deja claro **quién cambia por qué razón**.

---

### Regla de negocio: datos del sistema

```go
type SystemReport struct {
  ActiveUsers int `json:"active_users"`
  Errors      int `json:"errors"`
}

type ReportService struct{}

func (s *ReportService) Generate() SystemReport {
  return SystemReport{
    ActiveUsers: 120,
    Errors:      3,
  }
}
```

Este código cambia **solo** si cambia la lógica de negocio.

---

### Formateo: responsabilidad aislada

```go
type Formatter interface {
  Format(SystemReport) ([]byte, error)
}
```

Implementación JSON:

```go
type JSONFormatter struct{}

func (f *JSONFormatter) Format(report SystemReport) ([]byte, error) {
  return json.Marshal(report)
}
```

Si mañana necesitas XML, YAML u otro formato, añades otra implementación sin cambiar el resto del código.

---

### Handler HTTP: solo transporte

```go
type ReportHandler struct {
  Service   *ReportService
  Formatter Formatter
}

func (h *ReportHandler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
  report := h.Service.Generate()

  output, err := h.Formatter.Format(report)
  if err != nil {
    http.Error(w, err.Error(), http.StatusInternalServerError)
    return
  }

  w.Header().Set("Content-Type", "application/json")
  w.WriteHeader(http.StatusOK)
  w.Write(output)
}
```

Ahora el handler cambia **solo** si cambia el transporte HTTP.

---

### Caso de uso: orquestando el flujo de negocio

En sistemas listos para producción, es común tener una capa intermedia entre el handler y la lógica de negocio: el **caso de uso**.

Un caso de uso coordina el flujo de la aplicación sin conocer los detalles HTTP ni ningún formato de salida específico.

```go
type GenerateReportUseCase struct {
  Service *ReportService
}

func (u *GenerateReportUseCase) Execute() SystemReport {
  return u.Service.Generate()
}
```

Este componente cambia solo si cambia el **flujo del caso de uso**.

---

### Handler HTTP (con caso de uso)

```go
type ReportHandler struct {
  UseCase   *GenerateReportUseCase
  Formatter Formatter
}

func (h *ReportHandler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
  report := h.UseCase.Execute()

  output, err := h.Formatter.Format(report)
  if err != nil {
    http.Error(w, err.Error(), http.StatusInternalServerError)
    return
  }

  w.Header().Set("Content-Type", "application/json")
  w.WriteHeader(http.StatusOK)
  w.Write(output)
}
```

Ahora el handler sigue siendo responsable **solo del transporte HTTP**.

---

### Composición explícita en `main`

```go
func main() {
  service := &ReportService{}
  useCase := &GenerateReportUseCase{Service: service}
  formatter := &JSONFormatter{}

  handler := &ReportHandler{
    UseCase:   useCase,
    Formatter: formatter,
  }

  http.ListenAndServe(":8080", handler)
}
```

---

### Go Playground

Implementación de ejemplo: [https://go.dev/play/p/nBaa_i4iQT9](https://go.dev/play/p/nBaa_i4iQT9)

---

Esta composición deja claro cómo se conectan las responsabilidades, sin frameworks y sin acoplamiento rígido.

> En aplicaciones más grandes, la composición puede extraerse a un módulo de bootstrap, contenedor o inicialización.
> Aquí se mantiene en `main` para que las responsabilidades y dependencias queden explícitas.

---

## SRP en Go suele empezar con interfaces pequeñas

En Go, SRP tiende a aparecer de forma natural cuando creas **interfaces mínimas**, cada una con un rol bien definido.

En nuestro ejemplo, una responsabilidad clara es **formatear la respuesta de la API**.

```go
type Formatter interface {
  Format(Data) ([]byte, error)
}
```

Esta interfaz no sabe:

* si el formato es JSON o XML
* quién consumirá el resultado
* si se enviará por HTTP, se escribirá en un archivo o se publicará en una cola

Tiene un único objetivo: **transformar datos en una representación**.

---

## Implementación concreta: JSONFormatter

```go
type JSONFormatter struct{}

func (f *JSONFormatter) Format(data Data) ([]byte, error) {
  return json.Marshal(data)
}
```

Un detalle clave de Go aquí:

* las interfaces se implementan **implícitamente**
* no hay `implements`
* basta con que un struct tenga el método con la firma correcta

Eso reduce el acoplamiento sin añadir complejidad.

---

## ¿Y si necesito otro formato?

Ese es exactamente el escenario con el que ayuda SRP.

Si mañana la API debe responder en XML, simplemente añades otra implementación:

```go
type XMLFormatter struct{}

func (x *XMLFormatter) Format(data Data) ([]byte, error) {
  return xml.Marshal(data)
}
```

Ninguna otra parte del sistema necesita cambiar:

* la lógica de negocio sigue igual
* el handler sigue igual
* el caso de uso sigue igual

Cada formatter cambia por una razón: **el formato de salida**.

---

## Lo que suele salir mal

Un error común es poner todos los formatos en un único struct y usar condicionales:

```go
type Formatter struct {
  Format string
}

func (f *Formatter) Format(data Data) ([]byte, error) {
  switch f.Format {
  case "json":
    return json.Marshal(data)
  case "xml":
    return xml.Marshal(data)
  default:
    return nil, errors.New("unsupported format")
  }
}
```

Ahora este código tiene muchas razones para cambiar:

* un nuevo formato
* cambios de reglas
* validación
* comportamiento del manejo de errores

Eso viola **SRP** y tiende a crecer sin control.

---

## SRP no es "un struct por método"

En Go, SRP funciona mejor cuando dejas de pensar en términos de "clases" y empiezas a pensar en términos de **razones para cambiar**.

Eso a menudo se traduce en:

* structs simples
* interfaces pequeñas
* composición en el caso de uso o en `main`
* bajo acoplamiento entre capas

---

## Una regla práctica que funciona

> **Si un struct necesita importar `net/http` y `encoding/json` al mismo tiempo, probablemente tiene más de una responsabilidad.**

Esta heurística simple resuelve más problemas de SRP en el día a día que mucha teoría.

---

## Conclusión

SRP en Go no se trata de seguir el dogma de OOP.
Se trata de reducir el acoplamiento, dejar claras las responsabilidades y permitir cambios locales sin efectos secundarios.

Con interfaces pequeñas, structs simples y composición explícita, eso suele ser más que suficiente.

En el próximo post de la serie podemos explorar cómo SRP se conecta con handlers HTTP más grandes o cómo encaja en una arquitectura hexagonal en Go.

## Referencias

* [Blog Clean Coder](https://blog.cleancoder.com/uncle-bob/2014/05/08/SingleReponsibilityPrinciple.html)
* [Wikipedia - SRP](https://en.wikipedia.org/wiki/Single-responsibility_principle)
* [Wikipedia - Classes](https://en.wikipedia.org/wiki/Class_(computer_programming))
* [But Uncle Bob](http://www.butunclebob.com/ArticleS.UncleBob.PrinciplesOfOod)
* [Structs vs Classes](https://ttemporin.dev/diferencas-entre-structs-e-classes/)
* [Paper - SRP: The Single Responsibility Principle](https://drive.google.com/file/d/0ByOwmqah_nuGNHEtcU5OekdDMkk/view?resourcekey=0-AbuGpXQzwZcUGExkktKt0g)

## ¿Y si...?

¿Qué pasa si la API necesita soportar varios formatos al mismo tiempo? Ese tipo de problema es una gran introducción al siguiente principio.

¡Nos vemos allí!
