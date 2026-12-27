# Comparison with other programs

- For version 1.0: [Xerces-J and xmllint](#version-10-with-xerces-j-and-xmllint), with real documents.
- For version 1.1: [the Python library xmlschema](#version-11-with-xmlschema), with documents made by chance.

The other programs only serve for these comparisons. No code comes from them.

## Version 1.0 with Xerces-J and xmllint

The same schemas and documents go to this validator, to [Xerces-J](https://xerces.apache.org/xerces2-j/) and to `xmllint` of [libxml2](https://gitlab.gnome.org/GNOME/libxml2). A script prints each document with different answers.

| Set | Schemas | Documents |
| --- | --- | --- |
| `maven` | the schema of project files of [Maven](https://maven.apache.org/xsd/maven-4.0.0.xsd) | project files of Maven Central |
| `cyclonedx` | all versions of [CycloneDX](https://github.com/CycloneDX/specification) | the test documents of the project |
| `office` | the transitional schemas of [ECMA-376](https://ecma-international.org/publications-and-standards/standards/ecma-376/) for Word, PowerPoint and Excel | the parts of office files from the tests of three open source projects |

For each set the program also makes damaged documents. It takes a document whose answer is "valid" and changes one thing: it removes, repeats or renames an element, changes a value, adds an attribute, removes a character and so on. A seed decides on the changes, so the same seed gives the same documents. `damages.txt` in each set tells what was changed.

### Run it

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

### Result

With the defaults, this validator and Xerces-J 2.12.2 gave the same answer for all 3,886 documents: 886 originals and 3,000 damaged ones. `xmllint` of libxml2 2.9.13 gave another answer for 7 damaged documents. With the seed 2 and 8,000 damages in each set, 37 of 24,886 documents had different answers. In 35 of them `xmllint` was alone.

### The cases with different answers

| Document | This validator | Xerces-J | xmllint | What the standard says |
| --- | --- | --- | --- | --- |
| a hash with 127 digits, for the pattern `([a-fA-F0-9]{32})\|([a-fA-F0-9]{40})\|…\|([a-fA-F0-9]{128})` | invalid | invalid | valid | `cvc-pattern-valid`: no branch of the pattern allows 127 digits |
| `xsi:nil="x"` on an element that has no declaration or is not nillable | invalid | invalid | valid | `xsi:nil` has the type `boolean`, and `x` is not one of its values (Structures, section 2.6.2) |
| the value `24:00:00` as an address in `xsi:schemaLocation` | invalid | invalid | valid | the type is a list of `anyURI`. In RFC 2396 a relative address cannot have a colon in its first part, and a scheme starts with a letter |
| an element of another namespace where the content model does not allow it | invalid | invalid | valid | `cvc-complex-type.2.4` |
| a prefix without a declaration | invalid | invalid | valid | the names of a document need the [namespaces of XML](https://www.w3.org/TR/xml-names/) |
| `version="1."` in the XML declaration | invalid | invalid | valid | XML 1.0, production 26: a digit comes after the point |
| `encoding="UTF8"` in the XML declaration | valid | invalid | valid | XML 1.0, section 4.3.3: a processor may refuse an encoding that it does not know. `UTF8` is no registered name. XMLParser takes it for UTF-8 |

## Version 1.1 with xmlschema

The Python library [xmlschema](https://pypi.org/project/xmlschema/4.3.2/) validates with version 1.1 too. The directory `comparison/version-1.1` has twelve small schemas for it. Each one is about a part of the standard: assertions, inherited assertions, type alternatives, inheritable attributes, open content in both modes, `xs:override`, default values, groups `all`, the new types and facets, substitution groups, and constraints.

`comparison/version11.py` makes pairs of documents. The first document of a pair is valid. The second one is the same with one change: an element is removed, repeated, moved, renamed or added, or a value or an attribute changes. The same seed gives the same documents.

Both programs answer whether each document is valid. For a valid document they also have to agree on the type of each element and on all values, with the default ones. So a wrong alternative is found even when the document is valid with both types. This validator reads each document twice, as a text and as a tree, and both have to give the same errors.

### Run it

You need Python and the group `Suite` of the baseline.

```sh
pip install --require-hashes -r comparison/requirements.txt
python comparison/version11.py make /tmp/version11
```

```smalltalk
(XSComparison11 in: '/tmp/version11' asFileReference) run
```

```sh
python comparison/version11.py compare /tmp/version11
```

`--seed` and `--count` change the seed and the number of pairs for each schema. The defaults are 1 and 500, so there are 6,000 pairs. CI runs this on every version of Pharo, and it fails when an answer differs without a known reason.

### Result

With the seeds 1 and 2, all documents have the same answer, types and values, except for two known faults of xmlschema 4.3.2. The program counts them apart.

| Case | This validator | xmlschema | What the standard says |
| --- | --- | --- | --- |
| `1 9` as a `decimal` | invalid | valid | Datatypes 1.1, section 3.3.3.1: a decimal number is a sequence of digits with an optional sign and point. `whiteSpace` only removes the spaces around it |
| the year `99999999999999999999` | valid | stops with an error | Datatypes 1.1, section 3.3.11: a year can have more than four digits. A processor may have a limit for them. This one has none |

While the schemas were written, there were three more cases. The schemas and the program now go around them:

| Case | This validator | xmlschema | What the standard says |
| --- | --- | --- | --- |
| the assertion `@e = false()`, for an attribute `e="false"` of the type `boolean` | true | false | Structures 1.1, section 3.13.4.1: the attributes of the element have their typed values, so this is a comparison of two booleans |
| an element of two substitution groups, whose heads can stand at the same place | the schema is refused | the schema is accepted | `cos-nonambig`: an element of a document has to fit only one element of the content model |
| an error in an element below one with an inheritable attribute, in the mode `lax` | invalid | valid | the errors are lost, because the library adds them to a copy of its list. The mode `strict` finds them, and the program uses it |
