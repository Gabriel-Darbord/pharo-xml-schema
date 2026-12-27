# Speed and memory

## A large document

`validateFile:` reads and checks a document from start to end, and keeps only what later parts need:

- the elements that are open, so the memory grows with the depth and not with the size,
- the text of the current element,
- all values of the type `ID`, and all `IDREF` that have no ID yet,
- the values of `key` and `unique`, until the element with the constraint ends,
- all errors.

So a schema with a `key` for the whole document needs memory for each key. `validateTree:` needs the whole tree, and it keeps an assessment for each element. For a large file, use an `XSValidator` with [`whenElementEnds:`](validate.md#a-large-file).

`validate:` with a string keeps the string in the report, for the inspector. `validateFile:` keeps only the file.

## Assertions

An assertion of version 1.1 can look at all that is in its element. So the validator keeps a small copy of it: the elements, the typed values, the attributes and the text.

- Nothing is kept outside of an element whose type has such an assertion. A schema without assertions keeps nothing.
- An assertion that only looks at attributes, or at `$value`, needs no copy of the content. The value of the element itself, as in `. = 'x'` or `self::a = 'x'`, is its content and needs the copy.
- The copy goes away at the end of the outermost element that needs it.

So the place of an assertion matters. When each record of a long list has its own assertion, only one record is in memory at a time. An assertion on the root of the document keeps the whole document. `XSRetentionMeasure` in the group `Suite` measures this with 20,000 records, whose assertion compares two dates:

```smalltalk
(XSRetentionMeasure records: 20000) run traceCr
```

This is the answer of Pharo 14 on a computer with an Apple processor:

| Validation | Assertion | Milliseconds | Memory in KB | Kept nodes and characters |
| --- | --- | ---: | ---: | ---: |
| while reading | none | 293 | 52 | 0 |
| while reading | on each record | 456 | 65 | 39 |
| while reading | on the root | 508 | 28825 | 768895 |
| of a tree | none | 464 | 57096 | all |
| of a tree | on each record | 719 | 79611 | all |
| of a tree | on the root | 741 | 79755 | all |

A document with a million records and 93 megabytes took 24 seconds on the same computer. It needed 78 KB, and never kept more than 41 nodes and characters.

A validator knows how much it kept, and it has a limit for it:

```smalltalk
validator := XSValidator on: schema.
validator retention limit: 1000000.
report := validator validateFile: 'shipments.xml' asFileReference.
validator retention peak.
```

When an element needs more than the limit, its assertions have no answer. The report has the problem `resource-limit`, and the other checks go on.

## Schemas

Reading a schema costs more than checking a small document. Keep the `XSSchema` and use it again. Several processes can use the same schema at the same time.

The content model of a type becomes an automaton. Its states are made when a document first needs them, and each type keeps a limited number of them. A count is a number and not a copy, so `maxOccurs="1000000"` costs nothing. A group `all` has no automaton: it only remembers which elements came already.

## Regular expressions

No pattern takes exponential time. A pattern is an automaton whose states are made when a text needs them, and it reads each character once. It keeps a limited number of states.

A few patterns with counts in counts, such as `((a{1,9}){1,9}){1,9}`, would need very large states. The text is then matched in another way, whose time is a polynomial of the lengths of the pattern and of the text. Its memory grows with the square of the length of the text.

## Measure

This makes a document of about nine megabytes and measures the time to check it:

```smalltalk
schema := XSSchema fromString: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:element name="list"><xs:complexType><xs:sequence>
    <xs:element name="n" type="xs:int" maxOccurs="unbounded"/>
  </xs:sequence></xs:complexType></xs:element>
</xs:schema>'.
file := 'numbers.xml' asFileReference.
file writeStreamDo: [ :stream |
	stream << '<list>'.
	1 to: 700000 do: [ :each | stream << '<n>'; print: each; << '</n>' ].
	stream << '</list>' ].
[ schema validateFile: file ] timeToRun.
```
