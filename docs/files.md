# Find the files of a schema

A schema can name other files with `import`, `include` and `redefine`, and in version 1.1 with `override`. A *locator* finds them. The program gives the locator, so it decides what can be read. **Nothing comes from the network, except with an `XSNetworkLocator`.**

`XSSchema fromFile:` looks for them in the file system. For any other way, use an `XSSchemaLoader`:

```smalltalk
schema := XSSchemaLoader new
	locator: (XSFileLocator root: 'schemas' asFileReference);
	loadFile: 'schemas/order.xsd' asFileReference;
	schema
```

`version: '1.1'` before the first `load` chooses [version 1.1](version-1.1.md).

`loadFile:` also takes a file that is not on the disk, for example in `FileSystem memory`. The files that it names are then looked for in the same file system. Take one loader for each file system.

`loadAt:` does the same with an address, and `load:at:` with a text and its address. A loader can load several files before it answers the schema. The schema then has the components of all of them.

## The locators

| Locator | Where it looks |
| --- | --- |
| `XSFileLocator new` | in the file system, normally on the disk |
| `XSFileLocator root: aDirectory` | in the file system, but never outside of the directory |
| `XSMemoryLocator new` | in a dictionary of addresses and namespaces, see below |
| `XSNetworkLocator new` | on the network, with `http` and `https` |
| `aLocator , anotherLocator` | in the first one, then in the second one |

`XSMemoryLocator` can serve as a catalog. It takes a full address or a namespace:

```smalltalk
locator := XSMemoryLocator new
	at: 'urn:types' put: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" targetNamespace="urn:types">
  <xs:simpleType name="price"><xs:restriction base="xs:decimal"/></xs:simpleType>
</xs:schema>';
	yourself.

schema := XSSchemaLoader new
	locator: locator;
	load: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:t="urn:types">
  <xs:import namespace="urn:types"/>
  <xs:element name="total" type="t:price"/>
</xs:schema>' at: 'http://example.org/order.xsd';
	schema.

(schema validate: '<total>12.50</total>') isValid. "true"
```

The second argument of `load:at:` is the address of the text. The addresses in the text are relative to it. It can be nil when there are none.

## A locator of your own

Make a subclass of `XSLocator` with one method:

```smalltalk
contentsAt: aString namespace: aNamespace
	"Answer the bytes or the string of the document, or nil when I have none."
```

`aString` is the full address of the file. `aNamespace` is the namespace that is imported, or nil. Override also `locationFor:` when your locator knows the address for a namespace that is imported without one.

## A file that is not found

This is no error in itself, as the standard says. But a type or an element that is missing then is one: `src-resolve`. When `loadFile:` or `loadAt:` does not find its file, the rule is `schema_reference`.

A file that is found and is wrong is an error, always.

## A file with several addresses

Two files can name each other, and a file is read only once. The loader knows that `a b.xsd` and `a%20b.xsd` are the same address, as RFC 3986 says. A locator gets the address as it is written in the schema, completed to a full address.

## The schema that a document names

A document can name its schema with `xsi:schemaLocation`. The validator does not follow this, because a document from elsewhere should not choose its own rules. A program can ask for it:

```smalltalk
schema := XSSchemaLoader new
	locator: XSFileLocator new;
	loadHintsInFile: 'order.xml' asFileReference;
	schema.
```
