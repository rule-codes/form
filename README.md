# form

Use this package when you send or read application/x-www-form-urlencoded pairs with bracket keys.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/form", branch: "main")`
- `.product(name: "Form", package: "form")`
- `.product(name: "Form Macros", package: "form")`
- `.product(name: "Form JSON", package: "form")`, which needs `traits: ["JSON"]` on the `.package` line
- `.product(name: "Form XML", package: "form")`, which needs `traits: ["XML"]` on the `.package` line
- `.product(name: "Form Tagged", package: "form")`
- `.product(name: "Form ISO 4217", package: "form")`
- `.product(name: "Form ISO 3166", package: "form")`
- `.product(name: "Form ISO 639", package: "form")`
- `.product(name: "Form IETF RFC 3986", package: "form")`
- `.product(name: "Form IETF RFC 4122", package: "form")`
- `.product(name: "Form Domain", package: "form")`
- `.product(name: "Form IETF RFC 4648", package: "form")`
- `.product(name: "Form Decimal", package: "form")`
- `.product(name: "Form IETF RFC 3339", package: "form")`
- `.product(name: "Form IETF RFC 4291", package: "form")`
- `.product(name: "Form IETF RFC 6570", package: "form")`
- `.product(name: "Form IETF RFC 791", package: "form")`
- `.product(name: "Form IETF RFC 5646", package: "form")`
- `.product(name: "Form Version", package: "form")`, which needs `traits: ["Version"]` on the `.package` line

## Products

- `Form` (library)
- `Form Macros` (library)
- `Form JSON` (library): `Form.JSON(X.fields)` reads and writes a form value as JSON, and tells its shape; `JSON.Text` is a field whose text is a value's JSON, in ASCII
- `Form XML` (library): `XML.Coder(form: X.self)` reads and writes a form value as the text of an XML element
- `Form Tagged` (library)
- `Form ISO 4217` (library)
- `Form ISO 3166` (library)
- `Form ISO 639` (library)
- `Form IETF RFC 3986` (library)
- `Form IETF RFC 4122` (library)
- `Form Domain` (library)
- `Form IETF RFC 4648` (library)
- `Form Decimal` (library)
- `Form IETF RFC 3339` (library)
- `Form IETF RFC 4291` (library)
- `Form IETF RFC 6570` (library)
- `Form IETF RFC 791` (library)
- `Form IETF RFC 5646` (library)
- `Form Version` (library): `Version.Opaque` is a form field, read and written as its text

## Traits

- `IETF_RFC_3986`
- `JSON`
- `IETF_RFC_9562`
- `Domain`
- `Version`
- `ISO_3166`
- `ISO_4217`
- `ISO_639`
- `Tagged`
- `Macros`
- `IETF_RFC_4648`
- `Decimal`
- `IETF_RFC_3339`
- `IETF_RFC_4291`
- `IETF_RFC_6570`
- `IETF_RFC_791`
- `IETF_RFC_5646`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Form

- `Form` (enum)
- `Form.Absent` (enum)
- `Form.Array` (struct)
- `Form.Array.Buffer` (typealias)
- `Form.Array.Failure` (typealias)
- `Form.Array.Input` (typealias)
- `Form.Array.Output` (typealias)
- `Form.Arrays` (enum)
- `Form.Coded` (protocol)
- `Form.Coding` (protocol)
- `Form.Dictionary` (struct)
- `Form.Dictionary.Buffer` (typealias)
- `Form.Dictionary.Failure` (typealias)
- `Form.Dictionary.Input` (typealias)
- `Form.Dictionary.Output` (typealias)
- `Form.Entry` (struct)
- `Form.Entry.Buffer` (typealias)
- `Form.Entry.Failure` (typealias)
- `Form.Entry.Input` (typealias)
- `Form.Entry.Output` (typealias)
- `Form.Error` (enum)
- `Form.Member` (struct)
- `Form.Node` (enum)
- `Form.Node.Member` (struct)
- `Form.Notation` (enum)
- `Form.Numbered` (struct)
- `Form.Numbered.Buffer` (typealias)
- `Form.Numbered.Failure` (typealias)
- `Form.Numbered.Input` (typealias)
- `Form.Numbered.Output` (typealias)
- `Form.Optional` (struct)
- `Form.Optional.Buffer` (typealias)
- `Form.Optional.Failure` (typealias)
- `Form.Optional.Input` (typealias)
- `Form.Optional.Output` (typealias)
- `Form.Pair` (struct)
- `Form.Record` (struct)
- `Form.Record.Buffer` (typealias)
- `Form.Record.Failure` (typealias)
- `Form.Record.Input` (typealias)
- `Form.Record.Output` (typealias)
- `Form.Repeated` (struct)
- `Form.Repeated.Buffer` (typealias)
- `Form.Repeated.Failure` (typealias)
- `Form.Repeated.Input` (typealias)
- `Form.Repeated.Output` (typealias)
- `Form.Scalar` (struct)
- `Form.Scalar.Buffer` (typealias)
- `Form.Scalar.Failure` (typealias)
- `Form.Scalar.Input` (typealias)
- `Form.Scalar.Output` (typealias)

### Form_Macros

- `Form(keys:nulls:arrays:absent:)` (macro)

### Form_Macros_Implementation

- `Macro` (enum)
