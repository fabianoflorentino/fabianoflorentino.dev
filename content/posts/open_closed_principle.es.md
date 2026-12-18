---
date: '2026-02-05T02:31:46Z'
draft: false
title: 'Principio de Abierto/Cerrado'
translationKey: open_closed_principle
tags: [post, go, architecture, solid, ocp]
series: SOLID
image: /images/OCP.png
---

Este post es la parte 2 de una serie sobre SOLID. Sigue los demás artículos a través de la etiqueta [/solid](/es/tags/solid/).

En el post anterior hablamos sobre el **[Principio de Responsabilidad Única (SRP)](/es/posts/single_responsibility_principle/)** y cómo ayuda a reducir el acoplamiento, hacer explícitas las responsabilidades y permitir cambios locales en el código.

Ese post terminó con una provocación:

> *¿Qué pasa si la API necesita soportar varios formatos al mismo tiempo?*

Esta pregunta aparece naturalmente cuando pensamos en sistemas reales de producción, y es exactamente el tipo de problema que **no debería resolverse con `if`/`switch` esparcidos por ahí ni con duplicación de código**.

Ahí es donde pasamos al siguiente principio de la serie: el **Principio de Abierto/Cerrado (OCP)**.

---

## ¿Qué es el Principio de Abierto/Cerrado (OCP)?

En 1988, [Bertrand Meyer](https://en.wikipedia.org/wiki/Bertrand_Meyer) definió el principio con la siguiente afirmación:

> Un módulo debería estar **abierto para la extensión**, pero **cerrado para la modificación**.

Eso no significa "nunca volver a tocar el código", ni tampoco crear abstracciones complejas prematuramente.

En Go, OCP aparece de una forma mucho más pragmática: **interfaces pequeñas, contratos claros y composición explícita**.

---

## Volviendo al ejemplo anterior

En el **[post sobre SRP](/es/posts/single_responsibility_principle/)** empezamos con un handler HTTP que hacía de todo:

* parseaba la petición
* ejecutaba la lógica de negocio
* formateaba la respuesta

Después del refactor, el diseño quedó más claro:

* el handler pasó a ser responsable solo del transporte HTTP
* la lógica de negocio quedó aislada en un servicio / caso de uso
* el formateo de la respuesta se extrajo a una interfaz

Una de las partes clave fue el `Formatter`:

```go
type Formatter interface {
    Format(SystemReport) ([]byte, error)
}
```

En ese momento el foco era **SRP**: separar responsabilidades. Pero, sin darnos cuenta, ya habíamos hecho que el sistema estuviera **abierto para la extensión**.

---

## Nuevos formatos de datos

Volviendo a la pregunta al final del post anterior:

> *¿Qué pasa si la API necesita soportar varios formatos al mismo tiempo?*

Por ejemplo:

* XML
* YAML
* CSV

Si la lógica de formateo viviera dentro del handler o del caso de uso, **cada nuevo formato requeriría modificar código existente**, aumentando el [acoplamiento](https://en.wikipedia.org/wiki/Coupling_(computer_programming)) y el riesgo de romper accidentalmente algo que ya funcionaba.

Con un contrato ya definido, la solución correcta no es modificar, es **extender**.

---

## Extendiendo sin modificar

La implementación actual soporta JSON:

```go
type JSONFormatter struct{}

func (f *JSONFormatter) Format(report SystemReport) ([]byte, error) {
    return json.Marshal(report)
}
```

Ahora necesitamos soportar XML:

```go
type XMLFormatter struct{}

func (f *XMLFormatter) Format(report SystemReport) ([]byte, error) {
    return xml.Marshal(report)
}
```

No se requieren cambios en:

* handlers HTTP
* casos de uso
* servicios (si los hay)

El sistema permanece **cerrado para la modificación** y **abierto para la extensión**.

---

## OCP en Go

A diferencia de los lenguajes que dependen mucho de la herencia, en Go OCP aparece cuando podemos **añadir nuevo comportamiento** sin cambiar el código existente.

Hasta ahora, solo mostramos **sustitución** (cambiar JSON por XML). Ahora hagamos OCP aún más explícito con un **flujo de cambio real**, donde conviven múltiples comportamientos.

---

## Varios formatos al mismo tiempo

Ahora supón que la API debe responder con **JSON o XML**, dependiendo de la cabecera HTTP `Accept`.

> Importante: **no queremos cambiar el handler ni el caso de uso cada vez que se añada un nuevo formato**.

---

### Manteniendo el contrato

El contrato permanece exactamente igual:

```go
type Formatter interface {
    Format(SystemReport) ([]byte, error)
}
```

Sin cambios en la interfaz.

---

### Extensión por adición

Las implementaciones permanecen independientes:

```go
type JSONFormatter struct{}

func (f *JSONFormatter) Format(report SystemReport) ([]byte, error) {
    return json.Marshal(report)
}
```

Nuevo formato:

```go
type XMLFormatter struct{}

func (f *XMLFormatter) Format(report SystemReport) ([]byte, error) {
    return xml.Marshal(report)
}
```

Hasta ahora, solo se trata de **añadir código**.

---

### Creando un componente de composición

En lugar de esparcir `if`/`switch` por el handler, creamos un nuevo componente responsable solo de **organizar y seleccionar** los formatters disponibles:

```go
type FormatterRegistry struct {
    formatters map[string]Formatter
}

func NewFormatterRegistry() *FormatterRegistry {
    return &FormatterRegistry{
        formatters: map[string]Formatter{
            "application/json": &JSONFormatter{},
            "application/xml":  &XMLFormatter{},
        },
    }
}

func (r *FormatterRegistry) Get(contentType string) Formatter {
    return r.formatters[contentType]
}
```

Este componente es **nuevo**. No hubo que cambiar código existente.

> **Nota arquitectónica**
>
> `FormatterRegistry` **no forma parte del dominio**.
> Existe solo para **componer el sistema**, recopilando las extensiones posibles y cableando las implementaciones concretas.
>
> En la práctica, este tipo de código suele vivir en capas externas, como:
>
> * `main` / bootstrap
> * infraestructura
> * un módulo de composición dedicado
>
> Esta separación mantiene el dominio estable y refuerza la idea central de OCP:
> **los cambios externos no deberían forzar cambios en el núcleo del sistema**.

---

### Composición explícita en `main`

Aquí es donde OCP se vuelve más visible:

```go
func main() {
    service := NewReportService()
    registry := NewFormatterRegistry()

    useCase := NewGenerateReportUseCase(service, registry)
    handler := NewReportHandler(useCase)

    http.ListenAndServe(":8080", handler)
}
```

No hubo que cambiar ni el handler ni el caso de uso.

> En aplicaciones más grandes, la composición puede extraerse a una capa de bootstrap, contenedor o módulo de inicialización.
> Aquí se mantiene en `main` para que las responsabilidades y dependencias queden explícitas.

Si mañana necesitamos soportar YAML (o cualquier otro formato), el flujo es el mismo:

* crear una nueva implementación
* registrarla en la composición

---

## ¿Dónde está OCP en este flujo?

* los nuevos comportamientos se **añaden**
* el código existente permanece intacto
* el punto de variación queda aislado
* la composición ocurre en un solo lugar

El sistema crece mediante **extensión**, no modificación.

Intercambiar comportamientos está bien, pero **añadir comportamiento sin interferir con lo que ya funciona** es la verdadera ganancia de OCP.

---

## Conclusión

El Principio de Abierto/Cerrado no requiere frameworks ni arquitecturas complejas.

En el ejemplo que empezó con SRP, surge como una consecuencia natural de un buen diseño:

* responsabilidades bien definidas
* contratos claros
* composición explícita

Con eso, el sistema crece por adición, no por modificación.

---

## Próximo principio

Ahora que podemos extender el sistema con seguridad, surge otra pregunta:

> *¿Puede realmente cualquier implementación sustituir a otra sin causar efectos secundarios?*

En el próximo post hablaremos del **Principio de Sustitución de Liskov (LSP)** y mostraremos dónde muchas abstracciones "aparentemente correctas" empiezan a fallar.

Nos vemos allí.

---

## Referencias

* [Blog Clean Coder](https://blog.cleancoder.com/uncle-bob/2014/05/12/TheOpenClosedPrinciple.html)
* [Wikipedia](https://pt.wikipedia.org/wiki/Princ%C3%ADpio_do_aberto/fechado)
* [Blog Schembri](https://schembri.me/solid-the-open-closed-principle-ocp/)
