"
I test what else a schema can say in version 1.1: overrides, versions, default attributes, and freer content models and derivations.
"
Class {
	#name : 'XSSchema11Test',
	#superclass : 'XSVersion11TestCase',
	#category : 'XML-Schema-Tests-Version',
	#package : 'XML-Schema-Tests',
	#tag : 'Version'
}

{ #category : 'running' }
XSSchema11Test >> schemaOf: aDictionary [
	"Answer the schema of a.xsd. aDictionary has the definitions of each schema document."

	| locator |
	locator := XSMemoryLocator new.
	aDictionary keysAndValuesDo: [ :name :definitions | locator at: 'http://example.org/' , name put: (self sourceWith: definitions) ].
	^ (XSSchemaLoader version: '1.1')
		  locator: locator;
		  loadAt: 'http://example.org/a.xsd';
		  schema
]

{ #category : 'tests - types' }
XSSchema11Test >> testAllWithRepetitions [

	| schema |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:all><xs:element name="a" maxOccurs="2"/><xs:element name="b" minOccurs="2" maxOccurs="unbounded"/><xs:any namespace="urn:p" minOccurs="0" processContents="skip"/></xs:all></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r><b/><a/><x xmlns="urn:p"/><b/><b/><a/></r>' in: schema).
	self denyEmpty: (self rulesOf: '<r><b/><a/></r>' in: schema).
	self denyEmpty: (self rulesOf: '<r><b/><b/><a/><a/><a/></r>' in: schema)
]

{ #category : 'tests - versions' }
XSSchema11Test >> testConditionalInclusion [
	"The attributes of version control hide a part of the schema before anything else reads it."

	| type |
	type := '<xs:element name="r" type="xs:int" {1}/><xs:element name="r" type="xs:date" {2}/>'.
	#( #( 'vc:minVersion="1.1"' 'vc:maxVersion="1.1"' '1' ) #( 'vc:minVersion="1.2"' 'vc:minVersion="1.0" vc:maxVersion="1.2"'
	      '2026-01-01' ) #( 'vc:typeAvailable="xs:int"' 'vc:typeUnavailable="xs:int"' '1' )
	   #( 'vc:typeAvailable="xs:unknown"' 'vc:typeUnavailable="xs:unknown"' '2026-01-01' )
	   #( 'vc:facetAvailable="xs:assertion"' 'vc:facetUnavailable="xs:assertion"' '1' ) ) do: [ :each |
			self assertEmpty: (self rulesOf: '<r>' , each third , '</r>' in: (self schema: (type format: {
								   each first.
								   each second }))) ].
	self assertEmpty: (self schemaRulesOf: '<xs:nonsense vc:minVersion="2.0"/>').
	self denyEmpty: (self schemaRulesOf: '<xs:nonsense vc:minVersion="1.1"/>')
]

{ #category : 'tests - documents' }
XSSchema11Test >> testDefaultAttributes [

	| schema |
	schema := XSSchema
		          fromString:
		          '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" defaultAttributes="g"><xs:attributeGroup name="g"><xs:attribute name="id" type="xs:int" use="required"/></xs:attributeGroup><xs:element name="r"><xs:complexType/></xs:element><xs:element name="s"><xs:complexType defaultAttributesApply="false"/></xs:element></xs:schema>'
		          version: '1.1'.
	self assertEmpty: (self rulesOf: '<r id="1"/>' in: schema).
	self denyEmpty: (self rulesOf: '<r/>' in: schema).
	self assertEmpty: (self rulesOf: '<s/>' in: schema).
	self denyEmpty: (self rulesOf: '<s id="1"/>' in: schema)
]

{ #category : 'tests - types' }
XSSchema11Test >> testExtensionInTwoSteps [
	"This is the rule cos-ct-extends.1.5. The type d takes the element a away and brings it back with another type. One extension and one restriction of b cannot give this."

	| types |
	types := '<xs:complexType name="b"><xs:sequence><xs:element name="a" type="xs:int" minOccurs="0"/></xs:sequence></xs:complexType>
<xs:complexType name="c"><xs:complexContent><xs:restriction base="b"><xs:sequence/></xs:restriction></xs:complexContent></xs:complexType>
<xs:complexType name="d"><xs:complexContent><xs:extension base="c"><xs:sequence><xs:element name="{1}" type="{2}"/></xs:sequence></xs:extension></xs:complexContent></xs:complexType>'.
	self assert: ((self schemaRulesOf: (types format: #( 'a' 'xs:date' ))) includes: 'cos-ct-extends.1.5').
	self assertEmpty: (self schemaRulesOf: (types format: #( 'z' 'xs:date' )))
]

{ #category : 'tests - types' }
XSSchema11Test >> testExtensionOfAll [

	| schema |
	schema := self schema:
		          '<xs:complexType name="b"><xs:all><xs:element name="a"/></xs:all></xs:complexType><xs:element name="r"><xs:complexType><xs:complexContent><xs:extension base="b"><xs:all><xs:element name="b"/></xs:all></xs:extension></xs:complexContent></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r><b/><a/></r>' in: schema).
	self assertEmpty: (self rulesOf: '<r><a/><b/></r>' in: schema).
	self denyEmpty: (self rulesOf: '<r><a/></r>' in: schema)
]

{ #category : 'tests - types' }
XSSchema11Test >> testGroupInItself [
	"An attribute group may refer to itself in this version. A model group may not."

	self assertEmpty:
		(self schemaRulesOf: '<xs:attributeGroup name="g"><xs:attribute name="a"/><xs:attributeGroup ref="g"/></xs:attributeGroup>').
	self denyEmpty: (self schemaRulesOf: '<xs:group name="g"><xs:sequence><xs:group ref="g"/></xs:sequence></xs:group>')
]

{ #category : 'tests - types' }
XSSchema11Test >> testNamespaceOfLocalElement [

	| type |
	type := '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" targetNamespace="urn:t" xmlns="urn:t"><xs:complexType name="b"><xs:sequence><xs:any namespace="urn:q" processContents="skip"/></xs:sequence></xs:complexType><xs:element name="r"><xs:complexType><xs:complexContent>
<xs:restriction base="b"><xs:sequence><xs:element name="a" targetNamespace="urn:q" type="xs:int"/></xs:sequence></xs:restriction></xs:complexContent></xs:complexType></xs:element></xs:schema>'.
	type := XSSchema fromString: type version: '1.1'.
	self assertEmpty: (self rulesOf: '<r xmlns="urn:t"><a xmlns="urn:q">1</a></r>' in: type).
	self denyEmpty: (self rulesOf: '<r xmlns="urn:t"><a>1</a></r>' in: type).
	self
		assert: (self schemaRulesOf:
				 '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="a" targetNamespace="urn:q"/></xs:sequence></xs:complexType></xs:element>')
		equals: #( 'src-element.4.3' )
]

{ #category : 'tests - versions' }
XSSchema11Test >> testNewTypesNeedTheVersion [

	self should: [ XSSchema fromString: (self sourceWith: '<xs:element name="r" type="xs:dateTimeStamp"/>') ] raise: XSInvalidSchema.
	self assertEmpty: (self schemaRulesOf: '<xs:element name="r" type="xs:dateTimeStamp"/>')
]

{ #category : 'tests - documents' }
XSSchema11Test >> testOverride [

	| documents |
	documents := Dictionary new
		             at: 'a.xsd'
		             put:
			             '<xs:override schemaLocation="b.xsd"><xs:simpleType name="t"><xs:restriction base="xs:date"/></xs:simpleType><xs:simpleType name="unused"><xs:restriction base="xs:int"/></xs:simpleType></xs:override>';
		             at: 'b.xsd' put: '<xs:include schemaLocation="c.xsd"/><xs:element name="r" type="t"/>';
		             at: 'c.xsd'
		             put: '<xs:simpleType name="t"><xs:restriction base="xs:int"/></xs:simpleType><xs:element name="s" type="t"/>';
		             yourself.
	#( 'r' 's' ) do: [ :name |
			self assertEmpty: (self rulesOf: ('<{1}>2026-01-01</{1}>' format: { name }) in: (self schemaOf: documents)).
			self denyEmpty: (self rulesOf: ('<{1}>1</{1}>' format: { name }) in: (self schemaOf: documents)) ].
	self assert: ((self schemaOf: documents) typeNamed: 'unused') equals: nil
]

{ #category : 'tests - documents' }
XSSchema11Test >> testOverrideAndOriginalConflict [
	"The same document cannot be there with and without the change."

	| documents |
	documents := Dictionary new
		             at: 'a.xsd'
		             put:
			             '<xs:include schemaLocation="b.xsd"/><xs:override schemaLocation="b.xsd"><xs:element name="r" type="xs:date"/></xs:override>';
		             at: 'b.xsd' put: '<xs:element name="r" type="xs:int"/>';
		             yourself.
	self should: [ self schemaOf: documents ] raise: XSInvalidSchema
]

{ #category : 'tests - types' }
XSSchema11Test >> testRestrictionComparesContents [
	"Version 1.1 asks what the content models accept, and not how they are written."

	| types |
	types := '<xs:complexType name="b"><xs:sequence><xs:choice><xs:element name="a"/><xs:element name="b"/></xs:choice><xs:element name="c" minOccurs="0"/></xs:sequence></xs:complexType><xs:complexType name="d"><xs:complexContent><xs:restriction base="b"><xs:choice>{1}</xs:choice></xs:restriction></xs:complexContent></xs:complexType>'.
	self assertEmpty: (self schemaRulesOf:
			 (types format: { '<xs:sequence><xs:element name="b"/><xs:element name="c"/></xs:sequence><xs:element name="a"/>' })).
	self denyEmpty:
		(self schemaRulesOf: (types format: { '<xs:sequence><xs:element name="c"/></xs:sequence><xs:element name="a"/>' }))
]

{ #category : 'tests - types' }
XSSchema11Test >> testSeveralHeads [

	| schema |
	schema := self schema:
		          '<xs:element name="h" abstract="true"/><xs:element name="i" abstract="true"/><xs:element name="m" substitutionGroup="h i"/><xs:element name="r"><xs:complexType><xs:sequence><xs:element ref="h"/><xs:element ref="i"/></xs:sequence></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r><m/><m/></r>' in: schema).
	self denyEmpty: (self rulesOf: '<r><m/><i/></r>' in: schema)
]

{ #category : 'tests - types' }
XSSchema11Test >> testUnionRestrictsAnyType [
	"A list and a union derive from anySimpleType by restriction, so they can restrict an element without a type."

	self assertEmpty: (self schemaRulesOf:
			 '<xs:simpleType name="u"><xs:union memberTypes="xs:int xs:date"/></xs:simpleType><xs:complexType name="b"><xs:sequence><xs:element name="a"/></xs:sequence></xs:complexType><xs:complexType name="d"><xs:complexContent><xs:restriction base="b"><xs:sequence><xs:element name="a" type="u"/></xs:sequence></xs:restriction></xs:complexContent></xs:complexType>')
]

{ #category : 'tests - versions' }
XSSchema11Test >> testVersionIsChosen [
	"Nothing in a schema asks for a version. The caller chooses it, and 1.0 is the default."

	| source |
	source := self sourceWith: '<xs:complexType name="t"><xs:attribute name="a"/><xs:assert test="@a"/></xs:complexType>'.
	self assert: (XSSchema fromString: source version: '1.1') version name equals: '1.1'.
	self should: [ XSSchema fromString: source ] raise: XSInvalidSchema.
	self should: [ XSSchema fromString: source version: '1.0' ] raise: XSInvalidSchema.
	self assert: (XSSchema fromString: (self sourceWith: '')) version name equals: '1.0'.
	self should: [ XSSchema fromString: source version: '1.2' ] raise: Error
]
