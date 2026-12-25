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
