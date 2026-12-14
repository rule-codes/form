# form

Use this package when you send or read `application/x-www-form-urlencoded` name and value pairs whose names carry brackets, as Stripe's API does: `line_items[0][price_data][currency]=eur`. For a record, write `@Form` from the Form Macros product on the struct, with the trait `Macros` enabled (without it the product is empty): it gives the record one coder, `X.fields`, and makes it `Form.Coded`. The same coder serves a request body and a query: `parse(_:)` reads text or a list of `Form.Pair`, and `text(_:)` and `pairs(_:)` write them. The flat encoding of the pairs as text, with its percent escapes, is `WHATWG.Form_URL_Encoded` from whatwg-url, which this package uses. `@Named("key")` and `@Absent(value)` come from the Coder Macros product of coder, so one record can carry both `@Coded` from json and `@Form`, and both read the same key names. To read and write a `Tagged` value (tagged) as its underlying value, add the `Form Tagged` product and enable the trait `Tagged`; without the trait the product is empty.

## Laws

- A record is written as one pair per value, its members in the order they are declared. A nested record is written as `a[b]`, an array as `a[0]`, `a[1]` in its order, and a dictionary as `a[key]` with its keys ordered by their UTF-8 bytes. The rule nests: `line_items[0][price_data][product_data][name]`.
- Reading takes the pairs in any order and skips a name the record does not know. An array reads `a[0]`, `a[1]` in the order of their indices, and also `a[]`, `a[]` in the order given, where each empty bracket starts a new element. Indices must be `0` up to the count less one, each once; a gap or a mix of indices and empty brackets is refused with `Form.Error.shape`.
- A name given twice, or a name that is both a value and has members (`a=1&a[b]=2`), is refused with `Form.Error.repeated`.
- An empty array, an empty dictionary and a record with nothing to write write no pair; read back with no pair, they are empty again.
- A `nil` optional writes no pair, unless the record says `@Form(nulls: .written)`: then it is written as an empty value, `note=`, which is how Stripe unsets a field, and an empty value reads as `nil`. A missing pair reads as `nil` either way. The default is `.omitted` because a form has no null.
- A key is the property's name. `@Form(keys: .snake)` makes it snake case, by the same rule as json's `@Coded(keys: .snake)`: `successURL` is `success_url` and `lineItems` is `line_items`. `@Named("key")` on a property names its key and wins over the record's choice.
- A key that is missing takes the member's `absent:` value, written `@Absent(value)` on the property. Without one, the read fails with `Form.Error.missing`, which names the full path, such as `["line_items", "1", "quantity"]`.
- `String`, `Bool`, `Int`, `Int64` and `Double` are `Form.Coded` and are written as their `description`; a value that their string initializer refuses fails with `Form.Error.invalid`, which names the path, the text and the type. `Bool` is written `true` or `false`.
- `@Form` codes these types, arrays and optionals of what it codes, dictionaries with `String` keys of what it codes, and any `Form.Coded` type through its `fields`. An enum with a raw value that is `LosslessStringConvertible` is coded by its raw value when it states `Form.Coded`.
- A dictionary key that is empty or holds a bracket cannot be read back, so writing it fails with `Form.Error.invalid`.
- The top level of a form is a record: a lone value has no name to be written under.
- A name whose brackets do not close, or that has text after a closing bracket, is one plain name.
- `text(_:)` escapes every byte but letters, digits, `*`, `-`, `.` and `_`, brackets included, and writes a space as `+`; `parse(_:)` reads `+` as a space.
- A `Tagged` value, with the `Form Tagged` product, is `Form.Coded` when its underlying value is, and is read and written as that value.
- An `IETF.RFC.`4122`.UUID`, with the `Form IETF RFC 4122` product and the trait `IETF_RFC_4122`, is written as its hyphenated text in lowercase and read in either case; a text that is no UUID is refused.
