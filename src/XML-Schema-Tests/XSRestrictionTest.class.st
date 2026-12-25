"
I test which content models can restrict others, and which ones are ambiguous.
"
Class {
	#name : 'XSRestrictionTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Reading',
	#package : 'XML-Schema-Tests',
	#tag : 'Reading'
}

{ #category : 'helpers' }
XSRestrictionTest >> assertAmbiguous: aBoolean content: aString [

	| rule |
	rule := [
		        XSSchema fromString: (String streamContents: [ :stream |
					         stream << '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:complexType name="c">' << aString
					         << '</xs:complexType></xs:schema>' ]).
		        nil ]
		        on: XSInvalidSchema
		        do: [ :error | error problems first rule ].
	self assert: rule equals: (aBoolean ifTrue: [ 'cos-nonambig' ])
]

{ #category : 'helpers' }
XSRestrictionTest >> group: aKind of: aString [
	"aString has names, each with an occurrence sign as in a DTD. An underscore stands for a wildcard."

	^ '<xs:{1}>{2}</xs:{1}>' format: {
			  aKind.
			  ('' join: (aString substrings collect: [ :each | self particle: each ])) }
]

{ #category : 'helpers' }
XSRestrictionTest >> particle: aString [

	| range |
	range := #( '?' 'minOccurs="0"' '*' 'minOccurs="0" maxOccurs="unbounded"' '+' 'maxOccurs="unbounded"' ).
	range := (range indexOf: aString last asString) in: [ :index |
			         index = 0
				         ifTrue: [ '' ]
				         ifFalse: [ range at: index + 1 ] ].
	aString first = $_ ifTrue: [ ^ '<xs:any {1} processContents="lax"/>' format: { range } ].
	^ '<xs:element name="{1}" {2}/>' format: {
			  aString first asString.
			  range }
]

{ #category : 'helpers' }
XSRestrictionTest >> problemOf: aRestriction for: aBase [
	"Both are the content of a complex type. Answer the rule that the restriction breaks, or nil."

	[
		XSSchema fromString:
			('<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:complexType name="base">{1}</xs:complexType><xs:complexType name="derived"><xs:complexContent><xs:restriction base="base">{2}</xs:restriction></xs:complexContent></xs:complexType></xs:schema>'
				 format: {
						 aBase.
						 aRestriction }) ]
		on: XSInvalidSchema
		do: [ :error | ^ error problems first rule ].
	^ nil
]

{ #category : 'tests' }
XSRestrictionTest >> testAll [

	| base |
	base := self group: 'all' of: 'a b c?'.
	self assert: (self problemOf: (self group: 'sequence' of: 'b a') for: base) equals: nil.
	self assert: (self problemOf: (self group: 'sequence' of: 'b c?') for: base) equals: 'rcase-RecurseUnordered.2.3'.
	self assert: (self problemOf: (self group: 'choice' of: 'a b') for: base) equals: 'cos-particle-restrict.2'
]

{ #category : 'tests' }
XSRestrictionTest >> testAmbiguity [

	self assertAmbiguous: false content: (self group: 'sequence' of: 'a? b a').
	self assertAmbiguous: true content: (self group: 'sequence' of: 'a? a').
	self assertAmbiguous: true content: (self group: 'choice' of: 'a a').
	self assertAmbiguous: true content: (self group: 'sequence' of: 'a* _').
	self assertAmbiguous: false content: (self group: 'sequence' of: 'a _')
]

{ #category : 'tests' }
XSRestrictionTest >> testAmbiguityWithCounts [
	"The counts are large, but only small ones are needed to find the answer."

	self
		assertAmbiguous: false
		content: '<xs:sequence><xs:element name="a" minOccurs="100000" maxOccurs="100000"/><xs:element name="a"/></xs:sequence>'.
	self
		assertAmbiguous: true
		content: '<xs:sequence><xs:element name="a" minOccurs="99999" maxOccurs="100000"/><xs:element name="a"/></xs:sequence>'
]

{ #category : 'tests' }
XSRestrictionTest >> testAttributes [

	| base |
	base := '<xs:attribute name="a" type="xs:integer" use="required"/><xs:attribute name="b"/>'.
	self assert: (self problemOf: '<xs:attribute name="a" type="xs:int" use="required"/>' for: base) equals: nil.
	self assert: (self problemOf: '<xs:attribute name="b" use="prohibited"/>' for: base) equals: nil.
	self assert: (self problemOf: '<xs:attribute name="a" type="xs:int"/>' for: base) equals: 'derivation-ok-restriction.3'.
	self
		assert: (self problemOf: '<xs:attribute name="a" type="xs:string" use="required"/>' for: base)
		equals: 'derivation-ok-restriction.2.1.2'.
	self assert: (self problemOf: '<xs:attribute name="c"/>' for: base) equals: 'derivation-ok-restriction.2.2'
]

{ #category : 'tests' }
XSRestrictionTest >> testChoice [

	| base |
	base := self group: 'choice' of: 'a b c+'.
	self assert: (self problemOf: (self group: 'choice' of: 'a c') for: base) equals: nil.
	self assert: (self problemOf: (self group: 'sequence' of: 'c+') for: base) equals: nil.
	self assert: (self problemOf: (self group: 'choice' of: 'a d') for: base) equals: 'rcase-RecurseLax.2'.
	self assert: (self problemOf: (self group: 'sequence' of: 'a c') for: base) equals: 'rcase-MapAndSum.2'
]

{ #category : 'tests' }
XSRestrictionTest >> testSequence [

	| base |
	base := self group: 'sequence' of: 'a b? c*'.
	#( 'a' 'a b' 'a c+' 'a b c?' ) do: [ :each |
		self assert: (self problemOf: (self group: 'sequence' of: each) for: base) equals: nil ].
	#( 'b' 'a c b' 'a? b' 'a b d' ) do: [ :each |
		self assert: (self problemOf: (self group: 'sequence' of: each) for: base) equals: 'rcase-Recurse.2' ]
]

{ #category : 'tests' }
XSRestrictionTest >> testTypeOfAnElement [

	| content |
	content := '<xs:sequence><xs:element name="a" {1}/></xs:sequence>'.
	self assert: (self problemOf: (content format: #( 'type="xs:int"' )) for: (content format: #( 'type="xs:integer"' ))) equals: nil.
	self
		assert: (self problemOf: (content format: #( 'type="xs:integer"' )) for: (content format: #( 'type="xs:int"' )))
		equals: 'rcase-NameAndTypeOK.3.2.5'.
	self
		assert: (self problemOf: (content format: #( 'type="xs:int" nillable="true"' )) for: (content format: #( 'type="xs:int"' )))
		equals: 'rcase-NameAndTypeOK.3.2.1'.
	self
		assert: (self problemOf: (content format: #( 'type="xs:int" fixed="2"' )) for: (content format: #( 'type="xs:int" fixed="1"' )))
		equals: 'rcase-NameAndTypeOK.3.2.2'.
	self
		assert:
		(self problemOf: (content format: #( 'type="xs:int" fixed="01"' )) for: (content format: #( 'type="xs:int" fixed="1"' )))
		equals: nil
]

{ #category : 'tests' }
XSRestrictionTest >> testWildcard [

	| base |
	base := self group: 'sequence' of: '_+'.
	#( 'a' 'a+' 'a b' '_' ) do: [ :each | self assert: (self problemOf: (self group: 'sequence' of: each) for: base) equals: nil ].
	self assert: (self problemOf: (self group: 'sequence' of: 'a?') for: base) equals: 'rcase-NSCompat.2'.
	self assert: (self problemOf: (self group: 'choice' of: 'a? b') for: base) equals: 'rcase-NSRecurseCheckCardinality.2'
]
