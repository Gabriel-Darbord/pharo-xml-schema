"
I test the validation of documents: elements, types, content, attributes, IDs and the places of errors.
"
Class {
	#name : 'XSValidationTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Validation',
	#package : 'XML-Schema-Tests',
	#tag : 'Validation'
}

{ #category : 'running' }
XSValidationTest >> rulesOf: aDocument against: aString [
	"Answer the rules that the document breaks, in the order of its lines."

	^ ((self schema: aString) validate: (aDocument
			    copyReplaceAll: '<r'
			    with: '<r xmlns="urn:t" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xs="http://www.w3.org/2001/XMLSchema"'))
		  problems collect: [ :each | each rule ]
]

{ #category : 'running' }
XSValidationTest >> schema: aString [
	"Answer the schema with these definitions. Its target namespace is urn:t, and local elements are qualified."

	^ XSSchema fromString: (String streamContents: [ :stream |
				   stream
				   <<
				   '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns="urn:t" targetNamespace="urn:t" elementFormDefault="qualified">'
				   << aString << '</xs:schema>' ])
]

{ #category : 'tests - elements' }
XSValidationTest >> testAbstractElementAndType [

	self assert: (self rulesOf: '<r/>' against: '<xs:element name="r" abstract="true"/>') equals: #( 'cvc-elt.2' ).
	self
		assert: (self rulesOf: '<r/>' against: '<xs:element name="r" type="t"/><xs:complexType name="t" abstract="true"/>')
		equals: #( 'cvc-type.2' )
]

{ #category : 'tests - content' }
XSValidationTest >> testAll [

	| schema |
	schema := '<xs:element name="r"><xs:complexType><xs:all><xs:element name="a"/><xs:element name="b" minOccurs="0"/><xs:element name="c"/></xs:all></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r><c/><b/><a/></r>' against: schema).
	self assertEmpty: (self rulesOf: '<r><c/><a/></r>' against: schema).
	self assert: (self rulesOf: '<r><a/><b/></r>' against: schema) equals: #( 'cvc-complex-type.2.4' ).
	self assert: (self rulesOf: '<r><a/><c/><a/></r>' against: schema) equals: #( 'cvc-complex-type.2.4' )
]

{ #category : 'tests - content' }
XSValidationTest >> testAllErrorsAreFound [

	| schema |
	schema := '<xs:element name="r"><xs:complexType><xs:sequence>
	<xs:element name="a" type="xs:int"/><xs:element name="b" type="xs:int"/><xs:element name="c" type="xs:int"/></xs:sequence></xs:complexType></xs:element>'.
	self
		assert: (self rulesOf: '<r><a>x</a><c>y</c></r>' against: schema)
		equals: #( 'cvc-datatype-valid.1.2.1' 'cvc-complex-type.2.4' 'cvc-datatype-valid.1.2.1' ).
	self
		assert: (self rulesOf: '<r><a>1</a><z/><b>y</b><c>2</c></r>' against: schema)
		equals: #( 'cvc-complex-type.2.4' 'cvc-datatype-valid.1.2.1' ).
	self
		assert: (self rulesOf: '<r><a>1</a><z/><c>z</c></r>' against: schema)
		equals: #( 'cvc-complex-type.2.4' 'cvc-datatype-valid.1.2.1' ).
	self assert: (self rulesOf: '<r><a>1</a><b>1</b></r>' against: schema) equals: #( 'cvc-complex-type.2.4' )
]

{ #category : 'tests - attributes' }
XSValidationTest >> testAttributeWildcard [

	| schema |
	schema := '<xs:element name="r"><xs:complexType><xs:anyAttribute namespace="##targetNamespace" processContents="{1}"/></xs:complexType></xs:element><xs:attribute name="a" type="xs:int"/>'.
	self
		assert: (self rulesOf: '<r xmlns:t="urn:t" t:a="x" t:b="x"/>' against: (schema format: #( 'strict' ))) asBag
		equals: #( 'cvc-datatype-valid.1.2.1' 'cvc-attribute.1' ) asBag.
	self
		assert: (self rulesOf: '<r xmlns:t="urn:t" t:a="x" t:b="x"/>' against: (schema format: #( 'lax' )))
		equals: #( 'cvc-datatype-valid.1.2.1' ).
	self assertEmpty: (self rulesOf: '<r xmlns:t="urn:t" t:a="x" t:b="x"/>' against: (schema format: #( 'skip' ))).
	self assert: (self rulesOf: '<r a="1"/>' against: (schema format: #( 'skip' ))) equals: #( 'cvc-complex-type.3.2.2' )
]

{ #category : 'tests - attributes' }
XSValidationTest >> testAttributes [

	| schema |
	schema := '<xs:element name="r"><xs:complexType><xs:attribute name="a" type="xs:int" use="required"/><xs:attribute name="b" type="xs:int" fixed="01"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r a="1" b="1"/>' against: schema).
	self assert: (self rulesOf: '<r b="2"/>' against: schema) equals: #( 'cvc-au' 'cvc-complex-type.4' ).
	self assert: (self rulesOf: '<r a="x" c="2"/>' against: schema) equals: #( 'cvc-datatype-valid.1.2.1' 'cvc-complex-type.3.2.1' )
]

{ #category : 'tests - elements' }
XSValidationTest >> testBlockedTypeOfInstance [

	| schema |
	schema := '<xs:element name="r" type="a" block="{1}"/><xs:complexType name="a"/>
	<xs:complexType name="b"><xs:complexContent><xs:extension base="a"><xs:attribute name="x"/></xs:extension></xs:complexContent></xs:complexType>'.
	self assertEmpty: (self rulesOf: '<r xsi:type="b" x="1"/>' against: (schema format: #( 'restriction' ))).
	self assert: (self rulesOf: '<r xsi:type="b"/>' against: (schema format: #( 'extension' ))) equals: #( 'cvc-elt.4.3' )
]

{ #category : 'tests' }
XSValidationTest >> testByteOrderMarkInText [
	"U+FEFF is a mark only at the start of the bytes. In a text it is a character."

	| schema mark rules |
	schema := self schema: '<xs:element name="a" type="xs:string" fixed="fixed"/>'.
	mark := (Character value: 16rFEFF) asString.
	rules := [ :document | (schema validate: document) problems collect: [ :each | each rule ] as: Array ].
	#( 'utf-8' 'utf-16be' 'utf-16le' ) do: [ :encoding |
			| bytes |
			bytes := [ :text |
				         ('{1}<?xml version="1.0" encoding="{2}"?><a xmlns="urn:t">{3}</a>' format: {
						          mark.
						          (encoding first: (encoding size min: 6)).
						          text }) encodeWith: encoding ].
			self assert: (rules value: (bytes value: 'fixed')) equals: #(  ).
			self assert: (rules value: (bytes value: mark , 'fixed')) equals: #( 'cvc-elt.5.2.2.2.2' ).
			self assert: (rules value: (bytes value: 'fixed' , mark)) equals: #( 'cvc-elt.5.2.2.2.2' ) ].
	self assert: (rules value: ('<a xmlns="urn:t">{1}fixed</a>' format: { mark }) utf8Encoded) equals: #( 'cvc-elt.5.2.2.2.2' )
]

{ #category : 'tests - elements' }
XSValidationTest >> testDefaultForTypeOfInstance [
	"The default value has to belong to the type that the document chooses."

	self
		assert: (self rulesOf: '<r xsi:type="xs:byte"/>' against: '<xs:element name="r" type="xs:integer" default="1000"/>')
		equals: #( 'cvc-elt.5.1.1' )
]

{ #category : 'tests - places' }
XSValidationTest >> testDocumentThatIsNotWellFormed [

	| report |
	report := (self schema: '<xs:element name="r" type="xs:int"/>') validate: '<r xmlns="urn:t">
1</s>'.
	self deny: report isValid.
	self assert: report problems first rule equals: 'well-formed'.
	self assert: report problems first line equals: 2
]

{ #category : 'tests - content' }
XSValidationTest >> testEmptyContent [

	| schema |
	schema := '<xs:element name="r"><xs:complexType/></xs:element>'.
	self assertEmpty: (self rulesOf: '<r><!-- a comment --></r>' against: schema).
	self assert: (self rulesOf: '<r> </r>' against: schema) equals: #( 'cvc-complex-type.2.1' ).
	self assert: (self rulesOf: '<r><a/><a/></r>' against: schema) equals: #( 'cvc-complex-type.2.1' )
]

{ #category : 'tests - identifiers' }
XSValidationTest >> testEntities [

	| schema report |
	schema := XSSchema fromString:
		          '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="r" type="xs:ENTITY"/></xs:schema>'.
	report := schema validate: '<!DOCTYPE r [<!NOTATION n SYSTEM "n"><!ENTITY e SYSTEM "e" NDATA n><!ENTITY f "f">]><r>e</r>'.
	self assert: report isValid.
	report := schema validate: '<!DOCTYPE r [<!NOTATION n SYSTEM "n"><!ENTITY e SYSTEM "e" NDATA n><!ENTITY f "f">]><r>f</r>'.
	self assert: (report problems collect: [ :each | each rule ]) equals: #( 'cvc-simple-type.2.1' )
]

{ #category : 'tests - documents' }
XSValidationTest >> testEntitiesThatGrow [
	"Each entity names the one before ten times."

	| schema document report |
	schema := XSSchema fromString:
		          '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="a" type="xs:string"/></xs:schema>'.
	document := [ :levels |
		            String streamContents: [ :stream |
				            stream << '<!DOCTYPE a [<!ENTITY e0 "0123456789">'.
				            1 to: levels do: [ :level |
						            stream << '<!ENTITY e' print: level.
						            stream << ' "'.
						            10 timesRepeat: [
								            stream << '&e' print: level - 1.
								            stream << ';' ].
						            stream << '">' ].
				            stream << ']><a>&e' print: levels.
				            stream << ';</a>' ] ].
	self assert: (schema validate: (document value: 2)) isValid.
	report := schema validate: (document value: 9).
	self assert: (report problems collect: [ :each | each rule ] as: Array) equals: #( 'well-formed' )
]

{ #category : 'tests - documents' }
XSValidationTest >> testExternalEntityIsNotRead [

	| schema file report |
	schema := XSSchema fromString:
		          '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="a" type="xs:string"/></xs:schema>'.
	file := FileReference newTempFilePrefix: 'entity' suffix: '.txt'.
	[
		file writeStreamDo: [ :stream | stream << 'secret' ].
		report := schema validate: ('<!DOCTYPE a [<!ENTITY x SYSTEM "{1}">]><a>&x;</a>' format: { (XSUri forFile: file) }).
		self assert: (report problems collect: [ :each | each rule ] as: Array) equals: #( 'well-formed' ) ] ensure: [ file ensureDelete ]
]

{ #category : 'tests - elements' }
XSValidationTest >> testFixedAndDefault [

	| schema |
	schema := '<xs:element name="r" type="xs:decimal" fixed="1.0"/>'.
	self assertEmpty: (self rulesOf: '<r/>' against: schema).
	self assertEmpty: (self rulesOf: '<r>1</r>' against: schema).
	self assert: (self rulesOf: '<r>2</r>' against: schema) equals: #( 'cvc-elt.5.2.2.2.2' ).
	schema := '<xs:element name="r" fixed="a b"><xs:complexType mixed="true"><xs:sequence><xs:element name="c" minOccurs="0"/></xs:sequence></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r>a b</r>' against: schema).
	self assert: (self rulesOf: '<r>a  b</r>' against: schema) equals: #( 'cvc-elt.5.2.2.2.1' ).
	self assert: (self rulesOf: '<r>a b<c/></r>' against: schema) equals: #( 'cvc-elt.5.2.2.1' )
]

{ #category : 'tests - identifiers' }
XSValidationTest >> testIdentifiers [

	| schema |
	schema := '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="n" maxOccurs="unbounded"><xs:complexType><xs:attribute name="id" type="xs:ID"/><xs:attribute name="to" type="xs:IDREFS"/></xs:complexType></xs:element></xs:sequence></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r><n to="a b"/><n id="a"/><n id="b" to="b"/></r>' against: schema).
	self assert: (self rulesOf: '<r><n to="a c"/><n id="a"/></r>' against: schema) equals: #( 'cvc-id.1' ).
	self assert: (self rulesOf: '<r><n id="a"/><n id="a"/></r>' against: schema) equals: #( 'cvc-id.2' )
]

{ #category : 'tests - elements' }
XSValidationTest >> testNil [

	| schema |
	schema := '<xs:element name="r" type="xs:int" nillable="true"/>'.
	self assertEmpty: (self rulesOf: '<r xsi:nil="true"/>' against: schema).
	self assertEmpty: (self rulesOf: '<r xsi:nil="false">1</r>' against: schema).
	self assert: (self rulesOf: '<r xsi:nil="maybe">1</r>' against: schema) equals: #( 'cvc-datatype-valid.1.2.1' ).
	self assert: (self rulesOf: '<r xsi:nil="true">1</r>' against: schema) equals: #( 'cvc-elt.3.2.1' ).
	self assert: (self rulesOf: '<r xsi:nil="true"/>' against: '<xs:element name="r" type="xs:string"/>') equals: #( 'cvc-elt.3.1' ).
	self
		assert: (self rulesOf: '<r xsi:nil="true"/>' against: '<xs:element name="r" type="xs:int" nillable="true" fixed="1"/>')
		equals: #( 'cvc-elt.3.2.2' )
]

{ #category : 'tests - places' }
XSValidationTest >> testPlaceOfProblem [

	| problem |
	problem := ((self schema:
		             '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="i" type="xs:int" maxOccurs="9"/></xs:sequence></xs:complexType></xs:element>')
		            validate: '<r xmlns="urn:t">
  <i>1</i>
  <i>1</i><i>x</i>
</r>') problems first.
	self assert: problem line equals: 3.
	self assert: problem column equals: 11.
	self assert: problem path equals: '/r/i[3]'.
	self assert: problem asString equals: '3:11: cvc-datatype-valid.1.2.1: The value ''x'' is no int at /r/i[3]'
]

{ #category : 'tests - elements' }
XSValidationTest >> testRootWithoutDeclaration [

	self assert: (self rulesOf: '<r/>' against: '<xs:element name="x"/>') equals: #( 'cvc-elt.1' ).
	self assertEmpty: (self rulesOf: '<r xsi:type="xs:int">1</r>' against: '')
]

{ #category : 'tests - content' }
XSValidationTest >> testSimpleContent [

	| schema |
	schema := '<xs:element name="r"><xs:complexType><xs:simpleContent><xs:extension base="xs:int"><xs:attribute name="a"/></xs:extension></xs:simpleContent></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r a="1"> 7 </r>' against: schema).
	self assert: (self rulesOf: '<r>7<b/></r>' against: schema) equals: #( 'cvc-complex-type.2.2' ).
	self assert: (self rulesOf: '<r>x</r>' against: schema) equals: #( 'cvc-datatype-valid.1.2.1' )
]

{ #category : 'tests - content' }
XSValidationTest >> testSimpleTypeHasNoChildrenAndNoAttributes [

	| schema |
	schema := '<xs:element name="r" type="xs:string"/>'.
	self assert: (self rulesOf: '<r><a/></r>' against: schema) equals: #( 'cvc-type.3.1.2' ).
	self assert: (self rulesOf: '<r a="1"/>' against: schema) equals: #( 'cvc-type.3.1.1' )
]

{ #category : 'tests - content' }
XSValidationTest >> testSubstitutionGroup [

	| schema |
	schema := '<xs:element name="r"><xs:complexType><xs:sequence><xs:element ref="h"/></xs:sequence></xs:complexType></xs:element>
	<xs:element name="h" type="xs:integer" abstract="true"/><xs:element name="m" type="xs:byte" substitutionGroup="h"/>'.
	self assertEmpty: (self rulesOf: '<r><m>1</m></r>' against: schema).
	self assert: (self rulesOf: '<r><m>1000</m></r>' against: schema) equals: #( 'cvc-maxInclusive-valid' ).
	self assert: (self rulesOf: '<r><h>1</h></r>' against: schema) equals: #( 'cvc-elt.2' )
]

{ #category : 'tests - content' }
XSValidationTest >> testTextBetweenElements [

	| schema |
	schema := '<xs:element name="r"><xs:complexType mixed="{1}"><xs:sequence><xs:element name="a"/></xs:sequence></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r>x<a/>y</r>' against: (schema format: #( 'true' ))).
	self assert: (self rulesOf: '<r>x<a/>y</r>' against: (schema format: #( 'false' ))) equals: #( 'cvc-complex-type.2.3' )
]

{ #category : 'tests - content' }
XSValidationTest >> testTextInPieces [
	"A comment, a CDATA section and a reference divide the text."

	self assertEmpty: (self
			 rulesOf: '<r>1<!-- - -->2<![CDATA[3]]>&#x34;</r>'
			 against:
			 '<xs:element name="r"><xs:simpleType><xs:restriction base="xs:int"><xs:enumeration value="1234"/></xs:restriction></xs:simpleType></xs:element>')
]

{ #category : 'tests - elements' }
XSValidationTest >> testTypeOfInstance [

	| schema |
	schema := '<xs:element name="r" type="xs:integer" block="extension"/>'.
	self assertEmpty: (self rulesOf: '<r xsi:type="xs:byte">12</r>' against: schema).
	self assert: (self rulesOf: '<r xsi:type="xs:byte">1200</r>' against: schema) equals: #( 'cvc-maxInclusive-valid' ).
	self assert: (self rulesOf: '<r xsi:type="xs:string">12</r>' against: schema) equals: #( 'cvc-elt.4.3' ).
	self assert: (self rulesOf: '<r xsi:type="nothing">12</r>' against: schema) equals: #( 'cvc-elt.4.2' ).
	self assert: (self rulesOf: '<r xsi:type="q:nothing">12</r>' against: schema) equals: #( 'cvc-datatype-valid.1.2.1' )
]

{ #category : 'tests - content' }
XSValidationTest >> testWildcards [

	| schema |
	schema := '<xs:element name="r"><xs:complexType><xs:sequence><xs:any processContents="{1}" maxOccurs="unbounded"/></xs:sequence></xs:complexType></xs:element><xs:element name="n" type="xs:int"/>'.
	self
		assert: (self rulesOf: '<r><n>x</n><z><n>y</n></z></r>' against: (schema format: #( 'strict' )))
		equals: #( 'cvc-datatype-valid.1.2.1' 'cvc-elt.1' 'cvc-datatype-valid.1.2.1' ).
	self
		assert: (self rulesOf: '<r><n>x</n><z><n>y</n></z></r>' against: (schema format: #( 'lax' )))
		equals: #( 'cvc-datatype-valid.1.2.1' 'cvc-datatype-valid.1.2.1' ).
	self assertEmpty: (self rulesOf: '<r><n>x</n><z><n>y</n></z></r>' against: (schema format: #( 'skip' )))
]
