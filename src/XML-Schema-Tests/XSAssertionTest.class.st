"
I test the assertions of complex types and of simple types.
"
Class {
	#name : 'XSAssertionTest',
	#superclass : 'XSVersion11TestCase',
	#category : 'XML-Schema-Tests-Version',
	#package : 'XML-Schema-Tests',
	#tag : 'Version'
}

{ #category : 'tests - complex types' }
XSAssertionTest >> testAttributes [

	| schema |
	schema := self schema:
		          '<xs:element name="s"><xs:complexType><xs:attribute name="from" type="xs:date"/><xs:attribute name="to" type="xs:date"/><xs:assert test="@from le @to"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<s from="2026-01-05" to="2026-01-09"/>' in: schema).
	self assert: (self rulesOf: '<s from="2026-01-05" to="2026-01-04"/>' in: schema) equals: #( 'cvc-assertion' ).
	self assert: (self rulesOf: '<s to="2026-01-04"/>' in: schema) equals: #( 'cvc-assertion' )
]

{ #category : 'tests - complex types' }
XSAssertionTest >> testContent [

	| schema |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="n" type="xs:int" maxOccurs="9"/></xs:sequence><xs:attribute name="sum" type="xs:int"/><xs:assert test="sum(n) = @sum"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r sum="5"><n>2</n><n>3</n></r>' in: schema).
	self assert: (self rulesOf: '<r sum="6"><n>2</n><n>3</n></r>' in: schema) equals: #( 'cvc-assertion' )
]

{ #category : 'tests - complex types' }
XSAssertionTest >> testInheritedAssertions [
	"A derived type keeps the assertions of its base type, and they come first."

	| schema |
	schema := self schema:
		          '<xs:complexType name="b"><xs:attribute name="a" type="xs:int"/><xs:assert test="@a > 0"/></xs:complexType>
<xs:complexType name="e"><xs:complexContent><xs:extension base="b"><xs:assert test="@a lt 10"/></xs:extension></xs:complexContent></xs:complexType>
<xs:complexType name="d"><xs:complexContent><xs:restriction base="e"><xs:assert test="@a ne 5"/></xs:restriction></xs:complexContent></xs:complexType>
<xs:element name="r" type="d"/>'.
	self
		assert: ((schema typeNamed: 'd') allAssertions collect: [ :each | each expression source ])
		equals: #( '@a > 0' '@a lt 10' '@a ne 5' ).
	self assertEmpty: (self rulesOf: '<r a="3"/>' in: schema).
	#( '0' '10' '5' ) do: [ :each | self assert: (self rulesOf: '<r a="' , each , '"/>' in: schema) equals: #( 'cvc-assertion' ) ]
]

{ #category : 'tests - problems' }
XSAssertionTest >> testInvalidExpression [

	self assert: (self schemaRulesOf: '<xs:complexType name="t"><xs:assert test="1 +"/></xs:complexType>') equals: #( 'xpath-valid' ).
	self
		assert: (self schemaRulesOf:
				 '<xs:simpleType name="t"><xs:restriction base="xs:int"><xs:assertion test="$x"/></xs:restriction></xs:simpleType>')
		equals: #( 'xpath-valid' )
]

{ #category : 'tests - problems' }
XSAssertionTest >> testLimitIsNoAnswer [
	"Too much work leaves the question open. The document is not valid, and not invalid either."

	| schema report |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:attribute name="n" type="xs:integer"/><xs:assert test="count(1 to @n) > 0"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r n="5"/>' in: schema).
	report := schema validate: '<r n="1000000000000"/>'.
	self deny: report isValid.
	self assert: report isUndecided.
	self assert: report outcome equals: 'undecided'.
	self assert: report problems first isLimit.
	self assert: (schema validate: '<r n="0"/>') outcome equals: 'invalid'.
	self assert: (schema validate: '<r n="1"/>') outcome equals: 'valid'
]

{ #category : 'tests - simple types' }
XSAssertionTest >> testListsAndUnions [

	| schema |
	schema := self schema:
		          '<xs:simpleType name="l"><xs:restriction><xs:simpleType><xs:list itemType="xs:int"/></xs:simpleType><xs:assertion test="count($value) = count(distinct-values($value))"/></xs:restriction></xs:simpleType>
<xs:simpleType name="u"><xs:restriction><xs:simpleType><xs:union memberTypes="xs:int xs:date"/></xs:simpleType><xs:assertion test="if ($value instance of xs:date) then $value > xs:date(''2026-01-01'') else $value > 5"/></xs:restriction></xs:simpleType>
<xs:element name="r"><xs:complexType><xs:attribute name="l" type="l"/><xs:attribute name="u" type="u"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r l="1 2 3" u="6"/>' in: schema).
	self assertEmpty: (self rulesOf: '<r u="2026-05-01"/>' in: schema).
	self assert: (self rulesOf: '<r l="1 2 1"/>' in: schema) equals: #( 'cvc-assertions-valid' ).
	self assert: (self rulesOf: '<r u="2025-05-01"/>' in: schema) equals: #( 'cvc-assertions-valid' )
]

{ #category : 'tests - complex types' }
XSAssertionTest >> testMixedContentAndDefaults [

	| schema |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType mixed="true"><xs:sequence><xs:element name="b" type="xs:string" default="dog" minOccurs="0"/></xs:sequence><xs:assert test="string(.) = ''a dog'' and count(text()) = 1"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r>a <b/></r>' in: schema).
	self assertEmpty: (self rulesOf: '<r>a<!-- no node --> <b>dog</b></r>' in: schema).
	self assert: (self rulesOf: '<r>a <b>cat</b></r>' in: schema) equals: #( 'cvc-assertion' )
]

{ #category : 'tests - complex types' }
XSAssertionTest >> testNestedAssertions [
	"Each element sees only what is in it. The outer one also sees the typed values of the inner ones."

	| schema |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="i" maxOccurs="9"><xs:complexType><xs:sequence><xs:element name="v" type="xs:decimal"/></xs:sequence><xs:assert test="empty(..) and v &lt; 10"/></xs:complexType></xs:element></xs:sequence><xs:assert test="i/v = 4 and count(i) = 2"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r><i><v>4.0</v></i><i><v>5</v></i></r>' in: schema).
	self assert: (self rulesOf: '<r><i><v>4.0</v></i><i><v>11</v></i></r>' in: schema) equals: #( 'cvc-assertion' ).
	self assert: (self rulesOf: '<r><i><v>5</v></i></r>' in: schema) equals: #( 'cvc-assertion' )
]

{ #category : 'tests - complex types' }
XSAssertionTest >> testNilledElement [

	| schema |
	schema := self schema:
		          '<xs:element name="r" nillable="true"><xs:complexType><xs:simpleContent><xs:extension base="xs:int"><xs:assert test="empty($value) or $value > 1"/></xs:extension></xs:simpleContent></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:nil="true"/>' in: schema).
	self assert: (self rulesOf: '<r>1</r>' in: schema) equals: #( 'cvc-assertion' )
]

{ #category : 'tests - simple types' }
XSAssertionTest >> testNoCurrentItem [
	"An assertion of a simple type has only the variable. A dot is an error, so no value is valid."

	| schema |
	schema := self schema:
		          '<xs:element name="r"><xs:simpleType><xs:restriction base="xs:int"><xs:assertion test=". = 1"/></xs:restriction></xs:simpleType></xs:element>'.
	self assert: (self rulesOf: '<r>1</r>' in: schema) equals: #( 'cvc-assertions-valid' )
]

{ #category : 'tests - memory' }
XSAssertionTest >> testNothingIsKeptWithoutNeed [
	"An assertion about attributes or the value needs no tree."

	| schema validator |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="i" type="xs:string" maxOccurs="9"/></xs:sequence><xs:attribute name="a"/><xs:assert test="@a = ''x''"/></xs:complexType></xs:element>'.
	validator := XSValidator on: schema.
	self assert: (validator validate: '<r a="x"><i>one</i><i>two</i></r>') isValid.
	self assert: validator retention peak equals: 0
]

{ #category : 'tests - memory' }
XSAssertionTest >> testOnlyOneRecordIsKept [
	"Each record has its own assertion, so only one of them is kept at a time."

	| schema validator peaks |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="i" maxOccurs="unbounded"><xs:complexType><xs:sequence><xs:element name="a" type="xs:int"/><xs:element name="b" type="xs:int"/></xs:sequence><xs:assert test="a lt b"/></xs:complexType></xs:element></xs:sequence></xs:complexType></xs:element>'.
	peaks := #( 1 200 ) collect: [ :count |
			         validator := XSValidator on: schema.
			         self assert: (validator validate: (String streamContents: [ :stream |
							           stream << '<r>'.
							           count timesRepeat: [ stream << '<i><a>1</a><b>2</b></i>' ].
							           stream << '</r>' ])) isValid.
			         validator retention peak ].
	self assert: peaks first equals: peaks second.
	self assert: validator retention size isZero
]

{ #category : 'tests - simple types' }
XSAssertionTest >> testSimpleType [

	| schema |
	schema := self schema:
		          '<xs:simpleType name="even"><xs:restriction base="xs:int"><xs:assertion test="$value mod 2 = 0"/><xs:assertion test="$value ne 4"/></xs:restriction></xs:simpleType>
<xs:simpleType name="big"><xs:restriction base="even"><xs:assertion test="$value > 9"/></xs:restriction></xs:simpleType><xs:element name="r" type="big"/>'.
	self assertEmpty: (self rulesOf: '<r>10</r>' in: schema).
	#( '11' '4' '8' ) do: [ :each |
		self assert: (self rulesOf: '<r>' , each , '</r>' in: schema) equals: #( 'cvc-assertions-valid' ) ]
]

{ #category : 'tests - complex types' }
XSAssertionTest >> testSkippedContentHasNoTypes [

	#( #( 'lax' 'xs:int' ) #( 'skip' 'xs:untypedAtomic' ) ) do: [ :each |
			self assertEmpty: (self rulesOf: '<r><n>1</n></r>' in: (self schema:
						  ('<xs:element name="n" type="xs:int"/><xs:element name="r"><xs:complexType><xs:sequence><xs:any processContents="{1}"/></xs:sequence><xs:assert test="data(n) instance of {2}"/></xs:complexType></xs:element>'
							   format: each))) ]
]

{ #category : 'tests - complex types' }
XSAssertionTest >> testTheOwnElementHasNoType [
	"The element of an assertion has no type while the assertion looks at it. Its attributes and its children have theirs."

	| schema |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:simpleContent><xs:extension base="xs:int"><xs:attribute name="a" type="xs:int"/><xs:assert test="data(.) instance of xs:untypedAtomic and data(@a) instance of xs:int and $value instance of xs:int"/></xs:extension></xs:simpleContent></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r a="1">2</r>' in: schema)
]

{ #category : 'tests - memory' }
XSAssertionTest >> testTooMuchContent [
	"The content that is kept has a limit. Behind it the assertions have no result."

	| schema validator report |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="i" type="xs:string" maxOccurs="unbounded"/></xs:sequence><xs:attribute name="a"/><xs:assert test="count(i) > 1"/><xs:assert test="@a"/></xs:complexType></xs:element>'.
	validator := XSValidator on: schema.
	validator retention limit: 20.
	report := validator validate: '<r a="x"><i>one</i><i>two</i><i>three</i><i>four</i></r>'.
	self assert: (report problems collect: [ :each | each rule ]) equals: #( 'resource-limit' ).
	self assert: report isUndecided.
	self assert: (validator validate: '<r a="x"><i>1</i><i>2</i></r>') isValid
]

{ #category : 'tests - problems' }
XSAssertionTest >> testUnsupportedExpression [
	"The schema is not used, and the problem does not say that it is wrong."

	[
		self schema: '<xs:complexType name="t"><xs:assert test="replace(@a, ''x'', ''y'')"/></xs:complexType>'.
		self fail: 'The expression is not supported' ]
		on: XSInvalidSchema
		do: [ :error |
				self assert: error problems first isUnsupported.
				self assert: error problems first rule equals: 'unsupported' ]
]

{ #category : 'tests - complex types' }
XSAssertionTest >> testValue [
	"The variable value holds the value of simple content."

	| schema |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:simpleContent><xs:extension base="xs:int"><xs:attribute name="max" type="xs:int" default="10"/><xs:assert test="$value le @max"/></xs:extension></xs:simpleContent></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r>10</r>' in: schema).
	self assert: (self rulesOf: '<r>11</r>' in: schema) equals: #( 'cvc-assertion' ).
	self assertEmpty: (self rulesOf: '<r max="12">11</r>' in: schema).
	self assert: (self rulesOf: '<r>x</r>' in: schema) equals: #( 'cvc-datatype-valid.1.2.1' )
]

{ #category : 'tests - complex types' }
XSAssertionTest >> testXPathDefaultNamespace [
	"Names of elements without a prefix are in no namespace, unless xpathDefaultNamespace says something else."

	| source |
	source := '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" targetNamespace="urn:t" elementFormDefault="qualified"{1}><xs:element name="r"><xs:complexType><xs:sequence><xs:element name="a"/></xs:sequence><xs:assert test="a"/></xs:complexType></xs:element></xs:schema>'.
	self
		assert: (self rulesOf: '<r xmlns="urn:t"><a/></r>' in: (XSSchema fromString: (source format: { '' }) version: '1.1'))
		equals: #( 'cvc-assertion' ).
	self assertEmpty: (self
			 rulesOf: '<r xmlns="urn:t"><a/></r>'
			 in: (XSSchema fromString: (source format: { ' xpathDefaultNamespace="##targetNamespace"' }) version: '1.1'))
]
