"
I test the built-in types and the facets of version 1.1.
"
Class {
	#name : 'XSDatatypes11Test',
	#superclass : 'XSVersion11TestCase',
	#category : 'XML-Schema-Tests-Version',
	#package : 'XML-Schema-Tests',
	#tag : 'Version'
}

{ #category : 'running' }
XSDatatypes11Test >> is: aString valid: aType [

	^ (self rulesOf: '<r>' , aString , '</r>' in: (self schemaFor: aType)) isEmpty
]

{ #category : 'running' }
XSDatatypes11Test >> schemaFor: aType [

	^ self schema: '<xs:element name="r" type="' , aType , '"/>'
]

{ #category : 'tests' }
XSDatatypes11Test >> testAnyAtomicType [
	"The type holds all values that are no lists. A type cannot derive from it by restriction."

	self assert: (self is: 'x y' valid: 'xs:anyAtomicType').
	self denyEmpty: (self schemaRulesOf: '<xs:simpleType name="t"><xs:restriction base="xs:anyAtomicType"/></xs:simpleType>')
]

{ #category : 'tests' }
XSDatatypes11Test >> testDateTimeStamp [

	self assert: (self is: '2026-01-05T10:00:00Z' valid: 'xs:dateTimeStamp').
	self assert: (self is: '2026-01-05T10:00:00.5+14:00' valid: 'xs:dateTimeStamp').
	self deny: (self is: '2026-01-05T10:00:00' valid: 'xs:dateTimeStamp')
]

{ #category : 'tests' }
XSDatatypes11Test >> testDurations [

	self assert: (self is: '-P1Y2M' valid: 'xs:yearMonthDuration').
	self deny: (self is: 'P1Y2D' valid: 'xs:yearMonthDuration').
	self assert: (self is: 'P1DT2H3.5S' valid: 'xs:dayTimeDuration').
	self deny: (self is: 'P1M' valid: 'xs:dayTimeDuration').
	self deny: (self is: 'P1DT' valid: 'xs:dayTimeDuration')
]

{ #category : 'tests' }
XSDatatypes11Test >> testErrorType [
	"No value is valid for the type error."

	self deny: (self is: '' valid: 'xs:error').
	self deny: (self is: 'x' valid: 'xs:error')
]

{ #category : 'tests' }
XSDatatypes11Test >> testExplicitTimezone [

	| type |
	type := '<xs:element name="r"><xs:simpleType><xs:restriction base="xs:{1}"><xs:explicitTimezone value="{2}"/></xs:restriction></xs:simpleType></xs:element>'.
	#( 'date' '2026-01-05' 'time' '10:00:00' 'gYear' '2026' ) pairsDo: [ :name :value |
			| check |
			check := [ :kind :suffix |
				         (self rulesOf: '<r>' , value , suffix , '</r>' in: (self schema: (type format: {
								            name.
								            kind }))) asArray ].
			self assert: (check value: 'required' value: '') equals: #( 'cvc-explicitTimezone-valid' ).
			self assert: (check value: 'required' value: '+01:00') equals: #(  ).
			self assert: (check value: 'prohibited' value: 'Z') equals: #( 'cvc-explicitTimezone-valid' ).
			self assert: (check value: 'prohibited' value: '') equals: #(  ).
			self assert: (check value: 'optional' value: 'Z') equals: #(  ) ].
	self denyEmpty: (self schemaRulesOf: (type format: #( 'int' 'required' ))).
	self denyEmpty: (self schemaRulesOf:
			 '<xs:simpleType name="t"><xs:restriction base="xs:dateTimeStamp"><xs:explicitTimezone value="optional"/></xs:restriction></xs:simpleType>')
]

{ #category : 'tests' }
XSDatatypes11Test >> testInfinity [

	self assert: (self is: '+INF' valid: 'xs:double').
	self assert: (self is: '+INF' valid: 'xs:float').
	self deny: (self is: '+NaN' valid: 'xs:double')
]

{ #category : 'tests' }
XSDatatypes11Test >> testNotationInUnion [

	self
		assert: (self schemaRulesOf: '<xs:simpleType name="u"><xs:union memberTypes="xs:int xs:NOTATION"/></xs:simpleType>')
		equals: #( 'enumeration-required-notation' )
]

{ #category : 'tests' }
XSDatatypes11Test >> testSeveralIdentifiers [
	"An element can have more than one ID, and two of them can be the same when they name the same element."

	| schema |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="i" type="xs:ID" minOccurs="0" maxOccurs="2"/></xs:sequence><xs:attribute name="a" type="xs:ID"/><xs:attribute name="b" type="xs:ID"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r a="x" b="y"><i>z</i></r>' in: schema).
	self assertEmpty: (self rulesOf: '<r a="x"><i>x</i></r>' in: schema)
]

{ #category : 'tests' }
XSDatatypes11Test >> testUnionKeepsTheFacetsOfItsMembers [
	"In version 1.0 the members of a union in a union lose the facets of the inner union."

	| types document |
	types := self sourceWith:
		         '<xs:simpleType name="i"><xs:union memberTypes="xs:int xs:date"/></xs:simpleType><xs:simpleType name="j"><xs:restriction base="i"><xs:pattern value="[0-9]"/></xs:restriction></xs:simpleType><xs:simpleType name="u"><xs:union memberTypes="j xs:boolean"/></xs:simpleType><xs:element name="r" type="u"/>'.
	document := '<r>12</r>'.
	self should: [ (XSSchema fromString: types) isNotNil ].
	self denyEmpty: (self rulesOf: document in: (XSSchema fromString: types version: '1.1')).
	self assertEmpty: (self rulesOf: '<r>7</r>' in: (XSSchema fromString: types version: '1.1'))
]

{ #category : 'tests' }
XSDatatypes11Test >> testUnknownBlocks [
	"A block with an unknown name holds every character. But a block needs a name."

	| type |
	type := '<xs:element name="r"><xs:simpleType><xs:restriction base="xs:string"><xs:pattern value="{1}"/></xs:restriction></xs:simpleType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r>a</r>' in: (self schema: (type format: { '\p{IsNothingKnown}' }))).
	self assertEmpty: (self rulesOf: '<r>a</r>' in: (self schema: (type format: { '\P{IsGreek}' }))).
	#( '\p{Is}' '\p{Is a}' '\p{Xx}' ) do: [ :each | self denyEmpty: (self schemaRulesOf: (type format: { each })) ]
]

{ #category : 'tests' }
XSDatatypes11Test >> testYearZero [

	self assert: (self is: '0000-02-29' valid: 'xs:date').
	self assert: (self is: '0000' valid: 'xs:gYear').
	self deny: (self is: '-0001-02-29' valid: 'xs:date').
	self deny: (XSSchema fromString: (self sourceWith: '<xs:element name="r" type="xs:gYear"/>')) isNil.
	self denyEmpty:
		((XSSchema fromString: (self sourceWith: '<xs:element name="r" type="xs:gYear"/>')) validate: '<r>0000</r>') problems
]
