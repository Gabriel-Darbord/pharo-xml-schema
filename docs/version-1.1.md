# Version 1.1

XML Schema has two versions. This library checks documents with the rules of [1.0](https://www.w3.org/TR/xmlschema-1/) or with those of [1.1](https://www.w3.org/TR/xmlschema11-1/), and a program chooses one of them:

```smalltalk
schema := XSSchema fromString: aString version: '1.1'.
schema := XSSchema fromFile: 'order.xsd' asFileReference version: '1.1'.
schema := XSSchemaLoader new
	version: '1.1';
	loadFile: 'order.xsd' asFileReference;
	schema.
```

Without `version:` the version is 1.0. Nothing in a schema says which version it needs, so the library does not guess. A schema that uses an element of 1.1, such as `xs:assert`, is refused in the version 1.0.

The version belongs to the schema. The same messages validate a document in both versions, and the answer is the same kind of report.

The two versions also give different answers for some schemas without any new element. For example, 1.1 allows an element next to a wildcard that also takes it, and it compares a restriction with its base in another way. So choose 1.1 only for schemas that were written for it.

## Assertions

`xs:assert` stands in a complex type, and its expression has to be true for each element of that type:

```smalltalk
schema := XSSchema fromString: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:element name="shipment">
    <xs:complexType>
      <xs:sequence>
        <xs:element name="start" type="xs:date"/>
        <xs:element name="end" type="xs:date"/>
      </xs:sequence>
      <xs:assert test="end gt start"/>
    </xs:complexType>
  </xs:element>
</xs:schema>' version: '1.1'.

report := schema validate: '<shipment>
  <start>2026-05-04</start>
  <end>2026-05-01</end>
</shipment>'.
report problems do: [ :each | each traceCr ].
```

```
1:1: cvc-assertion: The assertion 'end gt start' of an anonymous type is not satisfied: it is false at /shipment
```

- The expression sees typed values. Here it compares two dates and not two strings.
- It sees the element, its attributes and all that is in it. It does not see what is around the element. Default values count.
- The type of an element or attribute is the one that it was checked with. When this is a union, only the value has the type of a member: `data(@a) instance of xs:int` can be true, and `@a instance of attribute(a, xs:int)` is false.
- A derived type also has the assertions of its base type.
- An expression that ends with an error, such as a division by zero, is not satisfied. The reason tells the error.

`xs:assertion` is a facet of a simple type. The value is the variable `$value`, for example `$value mod 2 eq 0`.

## Type alternatives

`xs:alternative` chooses the type of an element from its attributes. The first condition that is true wins. An alternative without a condition takes all others:

```smalltalk
schema := XSSchema fromString: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:element name="size" type="xs:anyType">
    <xs:alternative test="@unit = ''piece''" type="pieces"/>
    <xs:alternative test="@unit" type="measure"/>
    <xs:alternative type="xs:error"/>
  </xs:element>
  <xs:complexType name="measure">
    <xs:simpleContent>
      <xs:extension base="xs:decimal">
        <xs:attribute name="unit" type="xs:string"/>
        <xs:attribute name="exact" type="xs:boolean" default="true"/>
      </xs:extension>
    </xs:simpleContent>
  </xs:complexType>
  <xs:complexType name="pieces">
    <xs:simpleContent>
      <xs:extension base="xs:positiveInteger">
        <xs:attribute name="unit" type="xs:string"/>
      </xs:extension>
    </xs:simpleContent>
  </xs:complexType>
</xs:schema>' version: '1.1'.

size := (XMLDOMParser parse: '<size unit="metre">1.80</size>') root.
report := schema validateTree: size.
report isValid. "true"
(report typeOf: size) name localName. "'measure'"
(report alternativeOf: size) condition. "@unit"
report valueOf: size attribute: 'exact'. "true, a default value of the chosen type"

(schema validate: '<size unit="piece">3</size>') isValid. "true"
(schema validate: '<size unit="piece">1.80</size>') isValid. "false"
```

The type `xs:error` has no value at all. So an element without `unit` is always wrong here.

A condition sees the attributes of the element, and those that it inherits: an attribute with `inheritable="true"` also counts for all elements in its element. The attributes have no types yet, because the type is not chosen. An `xsi:type` in the document goes before the alternative, and it has to be derived from it.

## Open content

`xs:openContent` lets elements in that the content model does not name:

```smalltalk
schema := XSSchema fromString: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns="urn:order" targetNamespace="urn:order" elementFormDefault="qualified">
  <xs:element name="order">
    <xs:complexType>
      <xs:openContent mode="suffix">
        <xs:any namespace="##other" processContents="lax"/>
      </xs:openContent>
      <xs:sequence>
        <xs:element name="item" type="xs:string"/>
        <xs:element name="total" type="xs:decimal"/>
      </xs:sequence>
    </xs:complexType>
  </xs:element>
</xs:schema>' version: '1.1'.

(schema validate: '<order xmlns="urn:order" xmlns:p="urn:partner">
  <item>Book</item>
  <total>12.50</total>
  <p:colour>red</p:colour>
</order>') isValid. "true"

(schema validate: '<order xmlns="urn:order" xmlns:p="urn:partner">
  <item>Book</item>
  <p:colour>red</p:colour>
  <total>12.50</total>
</order>') isValid. "false"
```

With `suffix` the other elements stand after all children that the content model names. With `interleave` they stand in any place. `xs:defaultOpenContent` gives the same to all types of a schema document.

## What else 1.1 brings

- `xs:override` replaces components of another schema document.
- Attributes and elements with a `vc:` prefix, such as `vc:minVersion="1.1"`, leave parts of a schema out. The library knows the version 1.1, the built-in types and the facets of the standard.
- `defaultAttributes` gives a group of attributes to all complex types of a document.
- A wildcard can leave names out with `notNamespace` and `notQName`.
- A group `xs:all` can have elements that occur several times, wildcards, and extensions.
- An element can be in several substitution groups.
- An element can have several IDs, and an ID can have a default value.
- A `key` can refer to another one with `ref`, and paths can have an `xpathDefaultNamespace`.
- The types `dateTimeStamp`, `dayTimeDuration`, `yearMonthDuration`, `anyAtomicType` and `error`, and the facet `explicitTimezone`. The year 0 exists.

[Conformance](conformance.md) tells how all this is tested, and what is not checked.

## The expressions

Assertions use a part of [XPath 2.0](https://www.w3.org/TR/xpath20/) with its [functions](https://www.w3.org/TR/xpath-functions/). The library reads an expression together with the schema. A wrong expression refuses the schema with the rule `xpath-valid`.

An expression outside of this part also refuses the schema, but with the rule `unsupported`. Then the schema is not wrong. The library only cannot check it, and it never takes such an assertion for true.

| Part of XPath 2.0 | Supported |
| --- | --- |
| Paths | all axes that the standard asks for, names with `*`, tests such as `text()` and `element(a, xs:int)`, and predicates |
| Operators | `or`, `and`, `=`, `eq` and so on, `is`, `<<`, `>>`, `+`, `-`, `*`, `div`, `idiv`, `mod`, `to`, `union`, `intersect`, `except` |
| Control | `if`, `for`, `some`, `every` |
| Types | `instance of`, `treat as`, `cast as`, `castable as`, and constructors such as `xs:date('2026-05-04')`. They know the built-in types |
| Regular expressions of `matches` | those of XML Schema, and `^` at the start and `$` at the end of a branch. Without flags, references to groups and `*?` |

`schema-element()` and `schema-attribute()` are errors, because an assertion has no schema to look into.

These functions are supported:

`QName`, `abs`, `adjust-date-to-timezone`, `adjust-dateTime-to-timezone`, `adjust-time-to-timezone`, `avg`, `boolean`, `ceiling`, `codepoint-equal`, `codepoints-to-string`, `compare`, `concat`, `contains`, `count`, `current-date`, `current-dateTime`, `current-time`, `data`, `dateTime`, `day-from-date`, `day-from-dateTime`, `days-from-duration`, `default-collation`, `distinct-values`, `doc`, `doc-available`, `empty`, `ends-with`, `error`, `exactly-one`, `exists`, `false`, `floor`, `hours-from-dateTime`, `hours-from-duration`, `hours-from-time`, `implicit-timezone`, `in-scope-prefixes`, `index-of`, `insert-before`, `last`, `local-name`, `local-name-from-QName`, `lower-case`, `matches`, `max`, `min`, `minutes-from-dateTime`, `minutes-from-duration`, `minutes-from-time`, `month-from-date`, `month-from-dateTime`, `months-from-duration`, `name`, `namespace-uri`, `namespace-uri-for-prefix`, `namespace-uri-from-QName`, `nilled`, `node-name`, `normalize-space`, `not`, `number`, `one-or-more`, `position`, `prefix-from-QName`, `remove`, `resolve-QName`, `reverse`, `root`, `round`, `round-half-to-even`, `seconds-from-dateTime`, `seconds-from-duration`, `seconds-from-time`, `starts-with`, `string`, `string-join`, `string-length`, `string-to-codepoints`, `subsequence`, `substring`, `substring-after`, `substring-before`, `sum`, `timezone-from-date`, `timezone-from-dateTime`, `timezone-from-time`, `translate`, `true`, `unordered`, `upper-case`, `year-from-date`, `year-from-dateTime`, `years-from-duration`, `zero-or-one`.

These functions of the standard are not supported:

`base-uri`, `collection`, `deep-equal`, `document-uri`, `element-with-id`, `encode-for-uri`, `escape-html-uri`, `id`, `idref`, `iri-to-uri`, `lang`, `normalize-unicode`, `replace`, `resolve-uri`, `static-base-uri`, `tokenize`, `trace`.

`doc` finds no document. No expression reads a file or an address. All calls of `current-date()` and similar functions in one expression give the same time.

A program can ask with `XSFunctionLibrary supportedNames` and `XSFunctionLibrary unsupportedNames`.

### The conditions of alternatives

The standard lets a processor support only a [small part of XPath](https://www.w3.org/TR/xmlschema11-1/#coss-ta) in the conditions of alternatives, and this library does so. A condition compares attributes, constants and casts to built-in types with `=`, `!=`, `<`, `<=`, `>` and `>=`. An attribute alone, such as `@unit`, is true when the element has it. `and`, `or` and `not()` join such parts. Every other expression gives the problem `unsupported`.

### Limits

An expression cannot take all the time or all the memory:

- An evaluation stops after a million steps.
- An expression has 50,000 characters at most, and parentheses go 100 levels deep.
- The assertions of a document keep ten million nodes and characters at a time. `aValidator retention limit:` changes this. [Speed and memory](speed.md#assertions) tells when something is kept.

Behind a limit nobody knows the answer. The report then has a problem with the rule `resource-limit`, and `isValid` answers false.

A value whose own check has no answer is unknown for the expressions around it too. So when the assertion of a type `t` reaches a limit, another assertion that compares a value of this type also gives `resource-limit`, and not `cvc-assertion`. An assertion that does not use the value, such as `count(b) = 1`, still has its answer.

The same can happen to a value in a schema, such as a default value or an `xs:enumeration`. Then the schema is refused with `resource-limit` or `unsupported`, and the problem does not say that the value is wrong.

A limit can also stop the choice of a type alternative. Then nobody knows the type of the element. An assertion around it that asks for the type, for the value, or for an attribute that the type could add gives `resource-limit`. The name of the element and the attributes in the document are still known.

## Valid, invalid or unknown

`outcome` tells the three cases apart:

| `report outcome` | Meaning |
| --- | --- |
| `'valid'` | no problems |
| `'invalid'` | at least one rule of the standard is broken |
| `'undecided'` | no rule is broken, but a limit stopped a check. `isUndecided` answers true |

`isOpen` tells for one problem whether it is a limit or something unsupported. The problems of an `XSInvalidSchema` know this message too.
