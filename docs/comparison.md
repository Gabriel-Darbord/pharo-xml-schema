# Comparison with Xerces-J and xmllint

The same schemas and documents go to this validator, to [Xerces-J](https://xerces.apache.org/xerces2-j/) and to `xmllint` of [libxml2](https://gitlab.gnome.org/GNOME/libxml2). A script prints each document with different answers. The two programs only serve for this comparison. No code comes from them.

| Set | Schemas | Documents |
| --- | --- | --- |
| `maven` | the schema of project files of [Maven](https://maven.apache.org/xsd/maven-4.0.0.xsd) | project files of Maven Central |
| `cyclonedx` | all versions of [CycloneDX](https://github.com/CycloneDX/specification) | the test documents of the project |
| `office` | the transitional schemas of [ECMA-376](https://ecma-international.org/publications-and-standards/standards/ecma-376/) for Word, PowerPoint and Excel | the parts of office files from the tests of three open source projects |

For each set the program also makes damaged documents. It takes a document whose answer is "valid" and changes one thing: it removes, repeats or renames an element, changes a value, adds an attribute, removes a character and so on. A seed decides on the changes, so the same seed gives the same documents. `damages.txt` in each set tells what was changed.

## Run it

You need Java, `xmllint`, `curl`, `unzip` and the group `Suite` of the baseline.

```sh
comparison/fetch.sh /tmp/comparison
```

```smalltalk
(XSComparison in: '/tmp/comparison' asFileReference) run
```

```sh
comparison/compare.sh /tmp/comparison
```

The schemas, documents and programs are pinned by a commit, a version or a checksum. `seed:` and `count:` change the seed and the number of damaged documents in each set. The defaults are 1 and 1000.

## Result

With the defaults, this validator and Xerces-J 2.12.2 gave the same answer for all 3,886 documents: 886 originals and 3,000 damaged ones. `xmllint` of libxml2 2.9.13 gave another answer for 7 damaged documents. With the seed 2 and 8,000 damages in each set, 37 of 24,886 documents had different answers. In 35 of them `xmllint` was alone.

## The cases with different answers

| Document | This validator | Xerces-J | xmllint | What the standard says |
| --- | --- | --- | --- | --- |
| a hash with 127 digits, for the pattern `([a-fA-F0-9]{32})\|([a-fA-F0-9]{40})\|…\|([a-fA-F0-9]{128})` | invalid | invalid | valid | `cvc-pattern-valid`: no branch of the pattern allows 127 digits |
| `xsi:nil="x"` on an element that has no declaration or is not nillable | invalid | invalid | valid | `xsi:nil` has the type `boolean`, and `x` is not one of its values (Structures, section 2.6.2) |
| the value `24:00:00` as an address in `xsi:schemaLocation` | invalid | invalid | valid | the type is a list of `anyURI`. In RFC 2396 a relative address cannot have a colon in its first part, and a scheme starts with a letter |
| an element of another namespace where the content model does not allow it | invalid | invalid | valid | `cvc-complex-type.2.4` |
| a prefix without a declaration | invalid | invalid | valid | the names of a document need the [namespaces of XML](https://www.w3.org/TR/xml-names/) |
| `version="1."` in the XML declaration | invalid | invalid | valid | XML 1.0, production 26: a digit comes after the point |
| `encoding="UTF8"` in the XML declaration | valid | invalid | valid | XML 1.0, section 4.3.3: a processor may refuse an encoding that it does not know. `UTF8` is no registered name. XMLParser takes it for UTF-8 |
