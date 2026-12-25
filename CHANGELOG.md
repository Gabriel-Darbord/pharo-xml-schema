# Changelog

## Unreleased

- All built-in types of XML Schema 1.0, with their values, their order and all facets. The regular expressions of XML Schema, in which no pattern takes exponential time.
- `XSSchema` and `XSSchemaLoader` read schemas, with `import`, `include` and `redefine`. A schema that breaks a rule is refused with the name of the rule.
- Objects that find the files of a schema: in a file system, in memory, on the network when a program asks for it, or in a way of your own.
- `XSValidator` checks a document while it is read, or a tree in memory. A report has all errors, each one with its line, column, path, rule and reason.
- A program gets the type and the value of each element and attribute, and the default values.
- Pages for schemas and reports in the inspector.
- The test suite of the W3C as SUnit tests, and a comparison with Xerces-J and xmllint.
