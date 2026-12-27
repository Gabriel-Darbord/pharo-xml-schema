"
I test open content and the wildcards of version 1.1.
"
Class {
	#name : 'XSOpenContentTest',
	#superclass : 'XSVersion11TestCase',
	#category : 'XML-Schema-Tests-Version',
	#package : 'XML-Schema-Tests',
	#tag : 'Version'
}

{ #category : 'running' }
XSOpenContentTest >> partners: aMode [

	^ self schemaWith: '<xs:openContent mode="' , aMode , '"><xs:any namespace="##other" processContents="skip"/></xs:openContent>'
]

{ #category : 'running' }
XSOpenContentTest >> schemaWith: anOpenContent [
	"Answer a schema for the element r with the children a and b and with this open content."

	^ self schema: (String streamContents: [ :stream |
				   stream
					   << '<xs:element name="r"><xs:complexType>';
					   << anOpenContent;
					   << '<xs:sequence><xs:element name="a"/><xs:element name="b"/></xs:sequence></xs:complexType></xs:element>' ])
]

{ #category : 'tests - open content' }
XSOpenContentTest >> testDerivation [
	"An extension keeps the open content of its base and can add to it. A restriction has to say it again."

	| types |
	types := '<xs:complexType name="b"><xs:openContent><xs:any namespace="urn:p" processContents="skip"/></xs:openContent><xs:sequence><xs:element name="a"/></xs:sequence></xs:complexType><xs:element name="r" type="d"/><xs:complexType name="d"><xs:complexContent>{1}</xs:complexContent></xs:complexType>'.
	self assertEmpty: (self
			 rulesOf: '<r><a/><x xmlns="urn:p"/><b/></r>'
			 in:
			 (self schema: (types format: { '<xs:extension base="b"><xs:sequence><xs:element name="b"/></xs:sequence></xs:extension>' }))).
	self
		assert: (self schemaRulesOf: (types format:
					  { '<xs:extension base="b"><xs:openContent mode="suffix"><xs:any namespace="urn:p" processContents="skip"/></xs:openContent></xs:extension>' }))
		equals: #( 'cos-ct-extends.1.4.3.2.2.3' ).
	self denyEmpty: (self
			 rulesOf: '<r><a/><x xmlns="urn:p"/></r>'
			 in:
			 (self schema:
				  (types format: { '<xs:restriction base="b"><xs:sequence><xs:element name="a"/></xs:sequence></xs:restriction>' }))).
	self denyEmpty: (self schemaRulesOf: (types format:
				  { '<xs:restriction base="b"><xs:openContent><xs:any processContents="skip"/></xs:openContent><xs:sequence><xs:element name="a"/></xs:sequence></xs:restriction>' }))
]

{ #category : 'tests - wildcards' }
XSOpenContentTest >> testElementWinsOverWildcard [
	"A wildcard may allow the same element as a declaration next to it. The declaration takes the element."

	| content |
	content := '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="a" type="xs:int" minOccurs="0"/><xs:any processContents="skip" minOccurs="0"/></xs:sequence></xs:complexType></xs:element>'.
	self assert: (self rulesOf: '<r><a>x</a></r>' in: (self schema: content)) equals: #( 'cvc-datatype-valid.1.2.1' ).
	self assertEmpty: (self rulesOf: '<r><a>1</a><a>x</a></r>' in: (self schema: content)).
	self should: [ XSSchema fromString: (self sourceWith: content) ] raise: XSInvalidSchema.
	self
		assert:
		(self schemaRulesOf: '<xs:complexType name="t"><xs:sequence><xs:any minOccurs="0"/><xs:any/></xs:sequence></xs:complexType>')
		equals: #( 'cos-nonambig' )
]

{ #category : 'tests - wildcards' }
XSOpenContentTest >> testExcludedAttributes [

	| schema |
	schema := self schema:
		          '<xs:attribute name="known"/><xs:element name="r"><xs:complexType><xs:anyAttribute notQName="x ##defined" processContents="lax"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r y="1"/>' in: schema).
	self assert: (self rulesOf: '<r x="1"/>' in: schema) equals: #( 'cvc-complex-type.3.2.2' ).
	self assert: (self rulesOf: '<r known="1"/>' in: schema) equals: #( 'cvc-complex-type.3.2.2' )
]

{ #category : 'tests - wildcards' }
XSOpenContentTest >> testExcludedNames [

	| schema |
	schema := [ :attributes |
		          self schema:
			          ('<xs:element name="known"/><xs:element name="r"><xs:complexType><xs:sequence><xs:element name="a"/><xs:any {1} processContents="skip"/></xs:sequence></xs:complexType></xs:element>'
				           format: { attributes }) ].
	#( #( 'notQName="x"' '<x/>' '<y/>' ) #( 'notQName="##defined"' '<known/>' '<y/>' ) #( 'notQName="##definedSibling"'
	      '<a/>' '<known/>' ) #( 'notNamespace="##local"' '<x/>' '<x xmlns="urn:p"/>' )
	   #( 'notNamespace="urn:p urn:q"' '<x xmlns="urn:q"/>' '<x/>' ) ) do: [ :each |
			self denyEmpty: (self rulesOf: '<r><a/>' , each second , '</r>' in: (schema value: each first)).
			self assertEmpty: (self rulesOf: '<r><a/>' , each third , '</r>' in: (schema value: each first)) ]
]

{ #category : 'tests - open content' }
XSOpenContentTest >> testInterleave [

	| schema |
	schema := self partners: 'interleave'.
	#( '<r><a/><b/></r>' '<r><x xmlns="urn:p"/><a/><x xmlns="urn:p"/><x xmlns="urn:p"/><b/><x xmlns="urn:p"/></r>' ) do: [ :each |
		self assertEmpty: (self rulesOf: each in: schema) ].
	self assert: (self rulesOf: '<r><a/><x/><b/></r>' in: schema) equals: #( 'cvc-complex-type.2.4' ).
	self assert: (self rulesOf: '<r><a/><x xmlns="urn:p"/></r>' in: schema) equals: #( 'cvc-complex-type.2.4' )
]

{ #category : 'tests - open content' }
XSOpenContentTest >> testInvalidOpenContent [

	self
		assert: (self schemaRulesOf: '<xs:complexType name="t"><xs:openContent/><xs:sequence/></xs:complexType>')
		equals: #( 'src-ct.3' ).
	self
		assert: (self schemaRulesOf:
				 '<xs:complexType name="t"><xs:openContent mode="none"><xs:any/></xs:openContent><xs:sequence/></xs:complexType>')
		equals: #( 'src-ct.4' ).
	"The schema for schemas allows openContent in a restriction only before a content model."
	self denyEmpty: (self schemaRulesOf:
			 '<xs:complexType name="t"><xs:complexContent><xs:restriction base="xs:anyType"><xs:openContent><xs:any/></xs:openContent></xs:restriction></xs:complexContent></xs:complexType>')
]

{ #category : 'tests - open content' }
XSOpenContentTest >> testNone [
	"The mode none switches off the default of the schema."

	| schema content |
	content := '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:defaultOpenContent{1}><xs:any processContents="skip"/></xs:defaultOpenContent><xs:element name="r"><xs:complexType>{2}<xs:sequence><xs:element name="a"/></xs:sequence></xs:complexType></xs:element><xs:element name="e"><xs:complexType/></xs:element></xs:schema>'.
	schema := [ :attributes :own |
		          XSSchema
			          fromString: (content format: {
						           attributes.
						           own })
			          version: '1.1' ].
	self assertEmpty: (self rulesOf: '<r><x/><a/></r>' in: (schema value: '' value: '')).
	self denyEmpty: (self rulesOf: '<r><x/><a/></r>' in: (schema value: '' value: '<xs:openContent mode="none"/>')).
	self denyEmpty: (self rulesOf: '<r><x/><a/></r>' in: (schema value: ' mode="suffix"' value: '')).
	self denyEmpty: (self rulesOf: '<e><x/></e>' in: (schema value: '' value: '')).
	self assertEmpty: (self rulesOf: '<e><x/></e>' in: (schema value: ' appliesToEmpty="true"' value: ''))
]

{ #category : 'tests - open content' }
XSOpenContentTest >> testProcessContents [

	| schema |
	schema := self schema:
		          '<xs:element name="n" type="xs:int"/><xs:element name="r"><xs:complexType><xs:openContent><xs:any/></xs:openContent><xs:sequence><xs:element name="a"/></xs:sequence></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r><n>1</n><a/></r>' in: schema).
	self assert: (self rulesOf: '<r><n>x</n><a/></r>' in: schema) equals: #( 'cvc-datatype-valid.1.2.1' ).
	self denyEmpty: (self rulesOf: '<r><unknown/><a/></r>' in: schema)
]

{ #category : 'tests - open content' }
XSOpenContentTest >> testSuffix [
	"The other elements stand at the end, and never between the required children."

	| schema |
	schema := self partners: 'suffix'.
	self assertEmpty: (self rulesOf: '<r><a/><b/><x xmlns="urn:p"/><y xmlns="urn:p"/></r>' in: schema).
	#( '<r><a/><x xmlns="urn:p"/><b/></r>' '<r><x xmlns="urn:p"/><a/><b/></r>' ) do: [ :each |
		self denyEmpty: (self rulesOf: each in: schema) ]
]
