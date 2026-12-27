# Validate a document

## Read a schema

```smalltalk
schema := XSSchema fromFile: 'order.xsd' asFileReference.
```

This follows version 1.0 of the standard. `XSSchema fromFile: aFile version: '1.1'` follows [version 1.1](version-1.1.md).

This also reads the files that the schema includes, imports or redefines. [Find the files of a schema](files.md) tells where they come from. `XSSchema fromString:` reads a schema from a string.

A schema is read once, and it can validate any number of documents.

## A wrong schema

A schema that breaks a rule of the standard is refused with `XSInvalidSchema`. The exception has all problems:

```smalltalk
[ XSSchema fromString: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:element name="a" type="missing"/>
</xs:schema>' ]
	on: XSInvalidSchema
	do: [ :error | error problems do: [ :each | each traceCr ] ]
```

```
2:3: src-resolve.1: There is no type with the name missing
```

## The report

`validate:` takes a string or bytes, and `validateFile:` takes a file. Both answer an `XSReport`:

```smalltalk
report := schema validateFile: 'order.xml' asFileReference.
report isValid.
report problems.
```

A report has all errors of the document, not only the first one. Each one is an `XSProblem`:

| Message | Answer |
| --- | --- |
| `line`, `column` | the place of the start tag, from 1 |
| `path` | the element or the attribute, such as `/order/item[2]/@price` |
| `rule` | the rule of the standard, such as `cvc-complex-type.2.4` |
| `reason` | the reason, in English |
| `uri` | the address of the document, or nil |

A path uses names without namespaces. The number after a name counts the brothers with the same name.

Two rules leave open whether the document is valid: `resource-limit` and `unsupported`. See [valid, invalid or unknown](version-1.1.md#valid-invalid-or-unknown).

The rule `well-formed` is not one of XML Schema. It says that the text is not XML. Nothing after this place is checked.

One mistake gives one error where this is possible:

- An element that cannot stand at its place is reported, and what is in it is not checked. The elements after it are.
- When something is not checked because of an error, a missing key or ID could be in it. So no error says that a `keyref` or an `IDREF` leads to nothing.

## Values

The value of an element or an attribute is an object of Pharo:

| Type | Object |
| --- | --- |
| `decimal` | `ScaledDecimal`, without a limit for its digits |
| `integer` and the types derived from it | `Integer` |
| `float`, `double` | `Float` |
| `boolean` | `true` or `false` |
| `dateTime`, `date`, `time`, `gYear` and so on | `XSDateTime`, with `asDate`, `asTime` and `asDateAndTime` |
| `duration` | `XSDuration`, with `asDuration` when it has no months |
| `hexBinary`, `base64Binary` | `ByteArray` |
| `QName`, `NOTATION` | `XSName`, a namespace and a local name |
| a list | an `Array` of values |
| other types | `String` |

A union gives the value of the first member type that takes the text.

## A tree in memory

`validateTree:` takes a document or an element of XMLParser. Its report also knows the values:

```smalltalk
order := (XMLDOMParser parse: '<order day="2026-12-25"><item>Book</item><total>12.50</total></order>') root.
report := schema validateTree: order.

report valueOf: (order elementAt: 'total'). "12.50s2"
(report valueOf: order attribute: 'day') asDate. "25 December 2026"
report typeOf: (order elementAt: 'total').
```

In version 1.1 `alternativeOf:` answers the [type alternative](version-1.1.md#type-alternatives) that gave an element its type, or nil.

`valueOf:attribute:` also answers the default value of an attribute that the document does not have. `assessmentOf:` answers all that was found out about an element, as an `XSElementAssessment`.

The tree does not change. It has no lines and columns, so its errors have only a path.

## A large file

A validator can tell a program about each element at its end, while it reads the file. The file is never in memory as a whole:

```smalltalk
sum := 0.
report := (XSValidator on: schema)
	whenElementEnds: [ :element |
		element name localName = 'total' ifTrue: [ sum := sum + (element asObject ifNil: [ 0 ]) ] ];
	validateFile: 'orders.xml' asFileReference
```

The block gets an `XSElementAssessment`:

| Message | Answer |
| --- | --- |
| `name` | the name, an `XSName` |
| `asObject` | the value, or nil when there is none |
| `valueOfAttribute:` | the value of an attribute, also a default value |
| `attributes` | all attributes, also those with a default value |
| `isDefault` | whether the value comes from the schema |
| `declaration`, `type` | the declaration and the type in the schema |
| `alternative` | the type alternative that gave the type, or nil |
| `depth`, `path` | the place in the document. The root has the depth 0 |

An element with an error has a value only when its text is a value of its type. Look at the report before you trust the values.

## What a document cannot do

- A document cannot make the validator read a file or an address. External entities are not read. `xsi:schemaLocation` is only used when a program [asks for it](files.md#the-schema-that-a-document-names).
- The entities of a document can stand for ten million characters together. A document with more is refused, so that a small file cannot fill the memory.
