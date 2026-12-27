"
I test what the inspector shows of a schema and of a report.
"
Class {
	#name : 'XSToolsTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Tools',
	#package : 'XML-Schema-Tests',
	#tag : 'Tools'
}

{ #category : 'running' }
XSToolsTest >> linesOf: aCollection [

	^ aCollection
		  collect: [ :each |
				  {
					  each kind.
					  each nameLabel.
					  each occurs.
					  each typeLabel.
					  each valueLabel } ]
		  as: Array
]

{ #category : 'running' }
XSToolsTest >> schema [

	^ XSSchema fromString:
		  '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="order"><xs:complexType mixed="true"><xs:sequence>
	<xs:element name="total" type="price"/><xs:element name="part" type="part" maxOccurs="unbounded"/><xs:any namespace="##other" minOccurs="0" processContents="lax"/></xs:sequence>
	<xs:attribute name="paid" type="xs:boolean" default="false"/><xs:anyAttribute/></xs:complexType></xs:element>
	<xs:simpleType name="price"><xs:restriction base="xs:decimal"><xs:fractionDigits value="2"/></xs:restriction></xs:simpleType>
	<xs:complexType name="part"><xs:sequence><xs:element name="part" type="part" minOccurs="0"/></xs:sequence></xs:complexType></xs:schema>'
]

{ #category : 'running' }
XSToolsTest >> tabsOf: anObject [
	"Build the tabs of this package for anObject, and answer their titles."

	| builder pragmas |
	builder := SpPresenterBuilder newApplication: SpApplication new.
	pragmas := (Pragma allNamed: #inspectorPresentationOrder:title: from: anObject class to: anObject class) select: [ :each |
			           | selector context |
			           context := StInspectionContext fromPragma: each.
			           selector := (each methodSelector allButLast , 'Context:') asSymbol.
			           (anObject respondsTo: selector) ifTrue: [ anObject perform: selector with: context ].
			           context isActive ].
	^ (pragmas sorted: [ :a :b | a arguments first <= b arguments first ])
		  collect: [ :each |
				  self assert: (anObject perform: each methodSelector with: builder) isPresenter.
				  each arguments second ]
		  as: Array
]

{ #category : 'tests' }
XSToolsTest >> testElements [

	| order |
	order := XSSchemaItem forElement: (self schema elementNamed: 'order').
	self assert: (self linesOf: { order }) equals: #( #( 'element' 'order' '' 'anonymous' '' ) ).
	self
		assert: (self linesOf: order children)
		equals: #( #( 'attribute' 'paid' '0..1' 'boolean' 'default false' ) #( 'any attribute' '' '' '' 'any namespace, strict' )
			   #( 'sequence' '' '1' '' '' ) ).
	self
		assert: (self linesOf: order children last children)
		equals:
		#( #( 'element' 'total' '1' 'price' '' ) #( 'element' 'part' '1..*' 'part' '' ) #( 'any' '' '0..1' '' 'any namespace but no namespace, lax' ) )
]

{ #category : 'tests' }
XSToolsTest >> testExcerpt [

	| problem excerpt |
	problem := (self schema validate: '<order>
<total>1.234</total>
<part/></order>') problems first.
	excerpt := XSExcerpt
		           of: '<order>
<total>1.234</total>
<part/></order>'
		           around: problem
		           lines: 1.
	self assert: excerpt lastLine equals: 3.
	self
		assert: (excerpt text copyFrom: (excerpt intervalOf: problem) first to: (excerpt intervalOf: problem) last)
		equals: '<total>'
]

{ #category : 'tests' }
XSToolsTest >> testExcerptOfBytes [
	"The XML declaration names the encoding."

	| bytes report excerpt |
	bytes := String streamContents: [ :stream |
			         stream << '<?xml version="1.0" encoding="ISO-8859-1"?><order>' << (String with: (Character value: 233))
			         << '<total>x</total><part/></order>' ].
	report := self schema validate: bytes asByteArray.
	excerpt := XSExcerpt of: report source around: report problems first.
	self assert: excerpt text equals: bytes.
	report := self schema validate: (bytes copyReplaceAll: 'ISO-8859-1' with: 'UTF-8') utf8Encoded.
	excerpt := XSExcerpt of: report source around: report problems first.
	self assert: excerpt text equals: (bytes copyReplaceAll: 'ISO-8859-1' with: 'UTF-8')
]

{ #category : 'tests' }
XSToolsTest >> testExcerptOfLargeDocument [

	| document problem excerpt |
	document := String streamContents: [ :stream |
			            stream << '<order><total>1</total>'.
			            100 timesRepeat: [
					            stream
						            lf;
						            << '<part/>' ].
			            stream
				            lf;
				            << '<zzz/>';
				            lf;
				            << '</order>' ].
	problem := (self schema validate: document) problems first.
	excerpt := XSExcerpt of: document around: problem lines: 2.
	self assert: excerpt firstLine equals: 100.
	self assert: excerpt text equals: (String cr join: #( '<part/>' '<part/>' '<zzz/>' '</order>' )).
	self assert: (excerpt intervalOf: problem) equals: (17 to: 22)
]

{ #category : 'tests' }
XSToolsTest >> testExcerptWithByteOrderMark [
	"The mark at the start is no part of the text. The same character in the text counts as one, so that the place of the error is right."

	| mark document |
	mark := (Character value: 16rFEFF) asString.
	document := '<order><!--{1}--><total>x</total><part/></order>' format: { mark }.
	#( 'utf-8' 'utf-16be' 'utf-16le' ) do: [ :encoding |
			{
				''.
				mark } do: [ :start |
					| report problem excerpt |
					report := self schema validate: (start , document encodeWith: encoding).
					problem := report problems first.
					excerpt := XSExcerpt of: report source around: problem.
					self assert: excerpt text equals: document.
					self
						assert: (excerpt text copyFrom: (excerpt intervalOf: problem) first to: (excerpt intervalOf: problem) last)
						equals: '<total>' ] ]
]

{ #category : 'tests' }
XSToolsTest >> testExcerptWithoutSource [

	| report |
	report := self schema validate: '<zzz/>' readStream.
	self assertEmpty: (XSExcerpt of: report source around: report problems first)
]

{ #category : 'tests' }
XSToolsTest >> testInspectorTabs [
	"Each tab can be built."

	| report |
	report := self schema validate: '<order><total>x</total></order>'.
	self assert: (self tabsOf: self schema) equals: #( 'Elements' 'Types' ).
	self assert: (self tabsOf: report) equals: #( 'Errors' ).
	self assert: (self tabsOf: (self schema typeNamed: 'part')) equals: #( 'Content' )
]

{ #category : 'tests' }
XSToolsTest >> testItemsOfVersion11 [
	"The page of a type shows its assertions and its open content, and that of an element its alternatives."

	| schema |
	schema := XSSchema
		          fromString:
		          '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="r" type="t"><xs:alternative test="@a" type="u"/></xs:element><xs:complexType name="t"><xs:openContent mode="suffix"><xs:any namespace="##other"/></xs:openContent><xs:sequence/><xs:attribute name="a"/></xs:complexType><xs:complexType name="u"><xs:complexContent><xs:extension base="t"><xs:assert test="@a > 1"/></xs:extension></xs:complexContent></xs:complexType></xs:schema>'
		          version: '1.1'.
	self
		assert: ((schema elementNamed: 'r') inspectorItems collect: [ :each |
					 {
						 each kind.
						 each typeLabel.
						 each valueLabel } ])
		equals: #( #( 'alternative' 'u' 'if @a' ) #( 'alternative' 't' 'otherwise' ) ).
	self assert: ((schema typeNamed: 'u') inspectorItems last: 2) size equals: 2.
	self assert: (schema typeNamed: 'u') inspectorItems last valueLabel equals: '@a > 1'.
	self assert: (schema typeNamed: 't') inspectorItems last kind equals: 'open content'.
	self assert: ((schema typeNamed: 't') inspectorItems last valueLabel beginsWith: 'suffix, ')
]

{ #category : 'tests' }
XSToolsTest >> testTypeThatContainsItself [

	| item |
	item := XSSchemaItem forType: (self schema typeNamed: 'part').
	5 timesRepeat: [ item := item children first children first ].
	self assert: item nameLabel equals: 'part'
]

{ #category : 'tests' }
XSToolsTest >> testTypes [

	| items |
	items := XSSchemaItem sorted: self schema types by: [ :each | XSSchemaItem forType: each ].
	self
		assert: (self linesOf: items)
		equals: #( #( 'complex type' 'part' '' 'anyType' '' ) #( 'atomic type' 'price' '' 'decimal' 'fractionDigits 2' ) )
]
