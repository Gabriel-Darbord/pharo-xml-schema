"
I test the constraints key, unique and keyref.
"
Class {
	#name : 'XSIdentityTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Validation',
	#package : 'XML-Schema-Tests',
	#tag : 'Validation'
}

{ #category : 'running' }
XSIdentityTest >> rulesOf: aDocument against: aString [

	^ ((XSSchema fromString: (String streamContents: [ :stream |
			     stream << '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">' << aString << '</xs:schema>' ])) validate: aDocument)
		  problems collect: [ :each | each rule ]
]

{ #category : 'running' }
XSIdentityTest >> schemaWith: aString [
	"A root with parts. Each part has items with a number, a name and references to numbers."

	^ '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="part" maxOccurs="unbounded"><xs:complexType><xs:choice maxOccurs="unbounded" minOccurs="0">
	<xs:element name="item"><xs:complexType><xs:sequence><xs:element name="name" type="xs:string" minOccurs="0" nillable="true"/></xs:sequence><xs:attribute name="n" type="xs:decimal"/></xs:complexType></xs:element>
	<xs:element name="ref" type="xs:integer"/></xs:choice></xs:complexType>{1}</xs:element></xs:sequence></xs:complexType>{2}</xs:element>'
		  format: aString
]

{ #category : 'tests' }
XSIdentityTest >> testFieldWithTwoNodes [

	self
		assert: (self
				 rulesOf: '<r><part><item n="1"/><item n="2"/></part></r>'
				 against: (self schemaWith: { ''. '<xs:unique name="u"><xs:selector xpath="part"/><xs:field xpath="item/@n"/></xs:unique>' }))
		equals: #( 'cvc-identity-constraint.3' )
]

{ #category : 'tests' }
XSIdentityTest >> testFieldWithoutSimpleType [

	self
		assert: (self
				 rulesOf: '<r><part><item n="1"/></part></r>'
				 against: (self schemaWith: { ''. '<xs:unique name="u"><xs:selector xpath="part"/><xs:field xpath="item"/></xs:unique>' }))
		equals: #( 'cvc-identity-constraint.3' )
]

{ #category : 'tests' }
XSIdentityTest >> testKey [

	| schema |
	schema := self schemaWith: { ''. '<xs:key name="k"><xs:selector xpath=".//item"/><xs:field xpath="@n"/></xs:key>' }.
	self
		assert: (self rulesOf: '<r><part><item n="1"/><item/><item n="1"/></part></r>' against: schema)
		equals: #( 'cvc-identity-constraint.4.2.1' 'cvc-identity-constraint.4.2.2' )
]

{ #category : 'tests' }
XSIdentityTest >> testKeyWithNillableField [

	self
		assert: (self
				 rulesOf: '<r><part><item><name>a</name></item></part></r>'
				 against: (self schemaWith: { ''. '<xs:key name="k"><xs:selector xpath=".//item"/><xs:field xpath="name"/></xs:key>' }))
		equals: #( 'cvc-identity-constraint.4.2.3' )
]

{ #category : 'tests' }
XSIdentityTest >> testKeyrefBeforeItsKey [

	| schema |
	schema := self schemaWith:
		          { ''. '<xs:key name="k"><xs:selector xpath="part/item"/><xs:field xpath="@n"/></xs:key><xs:keyref name="f" refer="k"><xs:selector xpath="part/ref"/><xs:field xpath="."/></xs:keyref>' }.
	self assertEmpty: (self rulesOf: '<r><part><ref>1</ref></part><part><item n="1.0"/></part></r>' against: schema).
	self
		assert: (self rulesOf: '<r><part><ref>2</ref><ref>1</ref></part><part><item n="1"/></part></r>' against: schema)
		equals: #( 'cvc-identity-constraint.4.3' )
]

{ #category : 'tests' }
XSIdentityTest >> testKeyrefSeesNoKeysAround [
	"The key belongs to the root and the keyref to a part in it. Keys go up to a keyref around them, and never down."

	| schema |
	schema := self schemaWith: { '<xs:keyref name="f" refer="k"><xs:selector xpath="ref"/><xs:field xpath="."/></xs:keyref>'.
		          '<xs:key name="k"><xs:selector xpath="part/item"/><xs:field xpath="@n"/></xs:key>' }.
	self
		assert: (self rulesOf: '<r><part><item n="1"/><ref>1</ref></part></r>' against: schema)
		equals: #( 'cvc-identity-constraint.4.3' )
]

{ #category : 'tests' }
XSIdentityTest >> testKeyrefSeesNoKeysOfOtherParts [
	"The key and the keyref belong to the part. So a reference finds only the keys of its own part."

	| schema |
	schema := self schemaWith:
		          { '<xs:key name="k"><xs:selector xpath="item"/><xs:field xpath="@n"/></xs:key><xs:keyref name="f" refer="k"><xs:selector xpath="ref"/><xs:field xpath="."/></xs:keyref>'.
		          '' }.
	self assertEmpty:
		(self rulesOf: '<r><part><ref>1</ref><item n="1"/></part><part><item n="1"/><ref>1</ref></part></r>' against: schema).
	self
		assert: (self rulesOf: '<r><part><item n="1"/></part><part><ref>1</ref></part></r>' against: schema)
		equals: #( 'cvc-identity-constraint.4.3' )
]

{ #category : 'tests' }
XSIdentityTest >> testKeysGoUp [
	"The key belongs to a part and the keyref to the root. A key that two parts have counts for none of them."

	| schema |
	schema := self schemaWith: { '<xs:key name="k"><xs:selector xpath="item"/><xs:field xpath="@n"/></xs:key>'.
		          '<xs:keyref name="f" refer="k"><xs:selector xpath="part/ref"/><xs:field xpath="."/></xs:keyref>' }.
	self assertEmpty:
		(self rulesOf: '<r><part><ref>1</ref><ref>2</ref><item n="1"/></part><part><item n="2"/></part></r>' against: schema).
	self
		assert: (self rulesOf: '<r><part><ref>1</ref><item n="1"/></part><part><item n="1"/></part></r>' against: schema)
		equals: #( 'cvc-identity-constraint.4.3' ).
	self
		assert:
		(self
			 rulesOf: '<r><part><ref>1</ref><item n="1"/></part><part><item n="1"/></part><part><item n="1"/></part></r>'
			 against: schema)
		equals: #( 'cvc-identity-constraint.4.3' )
]

{ #category : 'tests' }
XSIdentityTest >> testTwoFields [

	| schema |
	schema := self schemaWith:
		          { ''. '<xs:unique name="u"><xs:selector xpath="part/item"/><xs:field xpath="@n"/><xs:field xpath="name"/></xs:unique>' }.
	self assertEmpty:
		(self rulesOf: '<r><part><item n="1"><name>a</name></item><item n="1"><name>b</name></item></part></r>' against: schema).
	self
		assert: (self rulesOf: '<r><part><item n="1"><name>a</name></item><item n="1"><name>a</name></item></part></r>' against: schema)
		equals: #( 'cvc-identity-constraint.4.1' )
]

{ #category : 'tests' }
XSIdentityTest >> testUnique [

	| schema |
	schema := self schemaWith: { ''. '<xs:unique name="u"><xs:selector xpath="part/item"/><xs:field xpath="@n"/></xs:unique>' }.
	self assertEmpty: (self rulesOf: '<r><part><item n="1"/><item/><item/></part><part><item n="2"/></part></r>' against: schema).
	self
		assert: (self rulesOf: '<r><part><item n="1"/></part><part><item n="1.0"/></part></r>' against: schema)
		equals: #( 'cvc-identity-constraint.4.1' )
]

{ #category : 'tests' }
XSIdentityTest >> testUniqueInEachPart [
	"The scope of the constraint is the element that has it."

	self assertEmpty: (self
			 rulesOf: '<r><part><item n="1"/></part><part><item n="1"/></part></r>'
			 against: (self schemaWith: { '<xs:unique name="u"><xs:selector xpath="item"/><xs:field xpath="@n"/></xs:unique>'.
					  '' }))
]

{ #category : 'tests' }
XSIdentityTest >> testValuesOfOtherTypesDiffer [
	"The string 1 is not the number 1."

	self
		assert: (self rulesOf: '<r><part><item n="1"><name>1</name></item></part></r>' against: (self schemaWith:
					  { ''. '<xs:unique name="u"><xs:selector xpath="part/item"/><xs:field xpath="@n"/></xs:unique><xs:keyref name="f" refer="u"><xs:selector xpath="part/item"/><xs:field xpath="name"/></xs:keyref>' }))
		equals: #( 'cvc-identity-constraint.4.3' )
]
