"
I test what a program gets from a validation: types, values and defaults, for a tree and for a document that is read once.
"
Class {
	#name : 'XSResultTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Validation',
	#package : 'XML-Schema-Tests',
	#tag : 'Validation'
}

{ #category : 'running' }
XSResultTest >> schema [

	^ XSSchema fromString:
		  '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="order"><xs:complexType><xs:sequence>
	<xs:element name="total" type="xs:decimal"/><xs:element name="day" type="xs:date" minOccurs="0"/><xs:element name="note" type="xs:string" default="none" minOccurs="0"/><xs:any minOccurs="0" namespace="urn:other" processContents="skip"/>
	</xs:sequence><xs:attribute name="paid" type="xs:boolean" default="false"/><xs:attribute name="n" type="xs:int"/></xs:complexType></xs:element></xs:schema>'
]

{ #category : 'tests' }
XSResultTest >> testDatesOfPharo [

	| found |
	(XSValidator on: self schema)
		whenElementEnds: [ :each | each name localName = 'day' ifTrue: [ found := each asObject ] ];
		validate: '<order><total>1</total><day>2026-12-25</day></order>'.
	self assert: found asDate equals: (Date year: 2026 month: 12 day: 25)
]

{ #category : 'tests' }
XSResultTest >> testElementsAreNotKept [
	"A large file does not fill the memory: an element that has ended is free."

	| schema document found |
	schema := XSSchema fromString:
		          '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="r"><xs:complexType><xs:sequence><xs:element name="n" type="xs:int" maxOccurs="unbounded"/></xs:sequence></xs:complexType></xs:element></xs:schema>'.
	document := String streamContents: [ :stream |
			            stream << '<r>'.
			            1 to: 1000 do: [ :each | stream << '<n>' << each printString << '</n>' ].
			            stream << '</r>' ].
	found := WeakArray new: 1001.
	(XSValidator on: schema)
		whenElementEnds: [ :each |
				found at: each position + each depth put: each.
				each depth = 0 ifTrue: [
							Smalltalk garbageCollect.
							self assert: (found count: [ :one | one isNotNil ]) < 10 ] ];
		validate: document
]

{ #category : 'tests' }
XSResultTest >> testElementsWhileReading [

	| found |
	found := OrderedCollection new.
	(XSValidator on: self schema)
		whenElementEnds: [ :each | found add: each name localName -> each asObject ];
		validate: '<order><total>1.5</total><day>2026-12-25</day></order>'.
	self assert: (found collect: [ :each | each key ] as: Array) equals: #( 'total' 'day' 'order' ).
	self assert: found first value equals: 1.5s1.
	self assert: found last value isNil
]

{ #category : 'tests' }
XSResultTest >> testPartOfTree [
	"The prefixes that are declared around the element count in it."

	| tree schema |
	schema := XSSchema fromString:
		          '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="q" type="xs:QName"/></xs:schema>'.
	tree := XMLDOMParser parse: '<a xmlns:p="urn:p"><q>p:x</q></a>'.
	self
		assert: ((schema validateTree: (tree root elementAt: 'q')) valueOf: (tree root elementAt: 'q'))
		equals: (XSName namespace: 'urn:p' localName: 'x')
]

{ #category : 'tests' }
XSResultTest >> testSchemaNamedByDocument [

	| locator loader document |
	locator := XSMemoryLocator new
		           at: 'http://e.org/a/n.xsd'
		           put: '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="n" type="xs:int"/></xs:schema>';
		           yourself.
	document := '<n xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="n.xsd" xsi:schemaLocation="urn:x missing.xsd">x</n>'.
	loader := XSSchemaLoader new
		          locator: locator;
		          loadHintsIn: document at: 'http://e.org/a/n.xml';
		          yourself.
	self assert: ((loader schema validate: document) problems collect: [ :each | each rule ]) equals: #( 'cvc-datatype-valid.1.2.1' )
]

{ #category : 'tests' }
XSResultTest >> testSchemaNamedTooLate [

	| loader |
	loader := XSSchemaLoader new.
	loader
		loadHintsIn: '<a><b xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="n.xsd"/></a>'
		at: 'http://e.org/n.xml'.
	self should: [ loader schema ] raise: XSInvalidSchema.
	self assert: loader problems first rule equals: 'schema-loc'
]

{ #category : 'tests' }
XSResultTest >> testSourcesGiveTheSameResult [
	"A string, bytes and streams of both."

	| document |
	document := '<order><total>x</total></order>'.
	{
		document.
		document asByteArray.
		document readStream.
		document asByteArray readStream } do: [ :each |
			self
				assert: ((self schema validate: each) problems collect: [ :problem | problem asString ])
				equals: #( '1:8: cvc-datatype-valid.1.2.1: The value ''x'' is no decimal at /order/total[1]' ) ]
]

{ #category : 'tests' }
XSResultTest >> testTree [

	| tree report |
	tree := XMLDOMParser parse: '<order n="7"><total>12.50</total><note/><o:other xmlns:o="urn:other"/></order>'.
	report := self schema validateTree: tree.
	self assert: report isValid.
	self assert: (report valueOf: (tree root elementAt: 'total')) equals: 12.5s2.
	self assert: (report valueOf: (tree root elementAt: 'note')) equals: 'none'.
	self assert: (report valueOf: tree root attribute: 'n') equals: 7.
	self deny: (report valueOf: tree root attribute: 'paid').
	self assert: (report assessmentOf: (tree root elementAt: 'note')) isDefault.
	self assert: (report typeOf: (tree root elementAt: 'total')) name localName equals: 'decimal'.
	self assert: (report typeOf: (tree root elementAt: 'o:other')) isNil
]

{ #category : 'tests' }
XSResultTest >> testTreeWithProblem [

	| tree report |
	tree := XMLDOMParser parse: '<order><total>x</total></order>'.
	report := self schema validateTree: tree.
	self assert: (report problems collect: [ :each | each path ]) equals: #( '/order/total[1]' ).
	self assert: (report valueOf: (tree root elementAt: 'total')) isNil
]

{ #category : 'tests' }
XSResultTest >> testTypesOfAttributes [

	| tree found |
	tree := XMLDOMParser parse: '<order n="7"><total>1</total></order>'.
	found := (self schema validateTree: tree) assessmentOf: tree root.
	self assert: (found attributes collect: [ :each | each name localName -> each type name localName ] as: Array) equals: {
			('n' -> 'int').
			('paid' -> 'boolean') }.
	self deny: (found attributeNamed: 'n') isDefault.
	self assert: (found attributeNamed: 'paid') isDefault
]

{ #category : 'tests' }
XSResultTest >> testValidatorCanBeUsedAgain [

	| validator |
	validator := XSValidator on: self schema.
	self deny: (validator validate: '<order><total>x</total></order>') isValid.
	self assert: (validator validate: '<order><total>1</total></order>') isValid
]

{ #category : 'tests' }
XSResultTest >> testValuesOfSeveralKinds [

	| schema values |
	schema := XSSchema fromString:
		          '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:p="urn:p"><xs:element name="r"><xs:complexType><xs:sequence><xs:any processContents="lax" maxOccurs="unbounded"/></xs:sequence></xs:complexType></xs:element>
	<xs:simpleType name="list"><xs:list itemType="xs:decimal"/></xs:simpleType><xs:simpleType name="size"><xs:union memberTypes="xs:int xs:token"/></xs:simpleType></xs:schema>'.
	values := OrderedCollection new.
	(XSValidator on: schema)
		whenElementEnds: [ :each | each depth = 1 ifTrue: [ values add: each asObject ] ];
		validate: '<r xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xs="http://www.w3.org/2001/XMLSchema">
	<v xsi:type="list">1 2.5</v><v xsi:type="size">12</v><v xsi:type="size"> very  large </v><v xsi:type="xs:hexBinary">0aFF</v><v xsi:type="xs:boolean">1</v><v xsi:type="xs:QName">xs:int</v><v>no type</v></r>'.
	self assert: values asArray equals: {
			#( 1 2.5s1 ).
			12.
			'very large'.
			#[ 10 255 ].
			true.
			(XSName schema: 'int').
			nil }
]
