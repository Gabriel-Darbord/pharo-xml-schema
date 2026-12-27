# XML Schema

[![CI](https://github.com/Gabriel-Darbord/pharo-xml-schema/actions/workflows/ci.yml/badge.svg)](https://github.com/Gabriel-Darbord/pharo-xml-schema/actions/workflows/ci.yml)
[![Pharo 13-15](https://img.shields.io/badge/Pharo-13--15-informational)](https://pharo.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

XML Schema checks an XML document against a W3C XML Schema (an `.xsd` file) in Pharo. It reports every error with its place, its rule and its reason. It also gives the values of a document as objects of Pharo, such as numbers and dates.

It follows two versions of the standard, and a program chooses one: 1.0 ([structures](https://www.w3.org/TR/xmlschema-1/), [datatypes](https://www.w3.org/TR/xmlschema-2/)) or 1.1 ([structures](https://www.w3.org/TR/xmlschema11-1/), [datatypes](https://www.w3.org/TR/xmlschema11-2/)). It is written in Pharo and calls no other program.

## Example

```smalltalk
schema := XSSchema fromString: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:element name="order">
    <xs:complexType>
      <xs:sequence>
        <xs:element name="item" type="xs:string" maxOccurs="unbounded"/>
        <xs:element name="total" type="xs:decimal"/>
      </xs:sequence>
      <xs:attribute name="day" type="xs:date" use="required"/>
    </xs:complexType>
  </xs:element>
</xs:schema>'.

report := schema validate: '<order day="2026-02-30">
  <item>Book</item>
  <total>12,50</total>
</order>'.

report isValid. "false"
report problems do: [ :each | each traceCr ].
```

The Transcript shows the line, the column, the rule of the standard, the reason and the path:

```
1:1: cvc-datatype-valid.1.2.1: The value '2026-02-30' is no date at /order/@day
3:3: cvc-datatype-valid.1.2.1: The value '12,50' is no decimal at /order/total[1]
```

## Version 1.1

Version 1.0 is the default. `version: '1.1'` asks for the other one. This schema uses three of its features:

```smalltalk
schema := XSSchema fromString: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:element name="shipment" type="shipment">
    <xs:alternative test="@by = ''air''" type="airShipment"/>
  </xs:element>
  <xs:complexType name="shipment">
    <xs:openContent mode="suffix"><xs:any namespace="##other" processContents="lax"/></xs:openContent>
    <xs:sequence>
      <xs:element name="start" type="xs:date"/>
      <xs:element name="end" type="xs:date"/>
    </xs:sequence>
    <xs:attribute name="by" type="xs:token"/>
    <xs:assert test="end gt start"/>
  </xs:complexType>
  <xs:complexType name="airShipment">
    <xs:complexContent><xs:extension base="shipment">
      <xs:attribute name="flight" type="xs:NMTOKEN" use="required"/>
    </xs:extension></xs:complexContent>
  </xs:complexType>
</xs:schema>' version: '1.1'.

"The shipment has to end after it starts."
(schema validate: '<shipment><start>2026-05-04</start><end>2026-05-01</end></shipment>') problems first rule. "'cvc-assertion'"

"An attribute chooses the type, and this type needs a flight."
(schema validate: '<shipment by="air"><start>2026-05-01</start><end>2026-05-04</end></shipment>') problems first rule. "'cvc-complex-type.4'"

"A partner adds an element of its own at the end."
(schema validate: '<shipment><start>2026-05-01</start><end>2026-05-04</end><p:van xmlns:p="urn:partner">12</p:van></shipment>') isValid. "true"
```

An assertion is written in a part of XPath 2.0. [Version 1.1](docs/version-1.1.md) has the list of what it can use. A schema with any other expression is refused with the reason `unsupported`.

## Load

```smalltalk
Metacello new
	baseline: 'XMLSchemaValidation';
	repository: 'github://Gabriel-Darbord/pharo-xml-schema:main/src';
	load
```

This also loads the tests and the pages for the inspector. A program that only validates needs the group `Core`:

```smalltalk
Metacello new
	baseline: 'XMLSchemaValidation';
	repository: 'github://Gabriel-Darbord/pharo-xml-schema:main/src';
	load: 'Core'
```

Both load [XMLParser](https://github.com/pharo-contributions/XML-XMLParser), which reads the XML.

## Documentation

- [Validate a document](docs/validate.md): schemas, errors, values, trees and large files.
- [Version 1.1](docs/version-1.1.md): assertions, type alternatives, open content, and the expressions that they can use.
- [Find the files of a schema](docs/files.md): `import`, `include`, and your own way to find them.
- [In the inspector](docs/inspector.md): look at a schema and at a report.
- [Conformance](docs/conformance.md): the test suite of the W3C, and the rules that are not checked.
- [Comparison](docs/comparison.md): the same documents with Xerces-J, xmllint and the Python library xmlschema.
- [Speed and memory](docs/speed.md): what costs time, and what stays small.
- [Changelog](CHANGELOG.md)

## What it does not cover

- XPath as a whole. Assertions have [a part of XPath 2.0](docs/version-1.1.md#the-expressions), and conditions of alternatives have the small part that the standard asks for. For queries in a document, use [XML-XPath](https://github.com/pharo-contributions/XML-XPath).
- XML 1.1. The library reads XML 1.0.
- DTDs. The document type of a document may declare entities and notations, but its rules are not checked. XMLParser can do this.
- External entities. They are not read.
- A few rules of the standard, see [the list](docs/conformance.md#rules-that-are-not-checked).

## Other projects

- [XML-XMLParser](https://github.com/pharo-contributions/XML-XMLParser) reads XML and validates it against a DTD, not against a schema. This project uses it to read.
- [XML-XPath](https://github.com/pharo-contributions/XML-XPath) finds nodes in a document, with the syntax of XPath 1.0 and extensions. An assertion needs the typed values and the operators of XPath 2.0, and a limit for its work. So this project has a small evaluator of its own, for assertions only, and it does not use XML-XPath.
- [noha/XML-Schema](https://github.com/noha/XML-Schema) reads a schema into objects, one for each element of the `.xsd` file. It does not check documents: its method `validate` sends a message that no class understands.
- [OpenPonk/xsd](https://github.com/OpenPonk/xsd) is a model of schemas for the modelling tool OpenPonk. It loads them, and it does not check documents.

This project does what they leave open: it refuses schemas that break a rule, and it validates documents. Its classes have the prefix `XS`.

## Development

The packages are in `src/`, in the Tonel format. The baseline has the groups `Core`, `Tools` (the inspector), `Suite` (the test suite of the W3C and the comparisons) and `Tests`. The default group is `Tests`.

The code comes under the [MIT licence](LICENSE). [Some tables](THIRD-PARTY.md) come from the Unicode Consortium and the W3C.
