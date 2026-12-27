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

{ #category : 'running' }
XSAssertionTest >> heavyType [
	"Answer a simple type t whose assertion needs too much work for the number 5."

	^ '<xs:simpleType name="t"><xs:restriction base="xs:int"><xs:assertion test="if ($value = 5) then count(1 to 5000000) gt 0 else true()"/></xs:restriction></xs:simpleType>'
]

{ #category : 'running' }
XSAssertionTest >> listSchema [

	^ self schema:
		  '<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="a" type="xs:string" maxOccurs="99"/></xs:sequence><xs:attribute name="p"/><xs:attribute name="q"/><xs:assert test="count(a) lt 100"/><xs:assert test="count(@p | @q) = 2"/></xs:complexType></xs:element>'
]

{ #category : 'running' }
XSAssertionTest >> schemaWithOpenValues: anExpression type: aString [
	"Answer a schema whose element a has an element b and an attribute c of this type, and an assertion."

	^ self schema: self heavyType , '<xs:simpleType name="u"><xs:union memberTypes="t xs:string"/></xs:simpleType>'
		  ,
			  ('<xs:element name="a"><xs:complexType><xs:sequence><xs:element name="b" type="{1}"/></xs:sequence><xs:attribute name="c" type="{1}"/><xs:assert test="{2}"/></xs:complexType></xs:element>'
				   format: {
						   aString.
						   (anExpression copyReplaceAll: '"' with: '&quot;') })
]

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

{ #category : 'tests - memory' }
XSAssertionTest >> testMalformedDocumentLeavesNothing [
	"A document that stops in the middle takes no room from the next one."

	| validator small |
	validator := XSValidator on: self listSchema.
	validator retention limit: 60.
	small := '<r p="1" q="2"><a>x</a></r>'.
	self assert: (validator validate: small) isValid.
	self
		assert:
			((validator validate: '<r p="1" q="2"><a>' , (String new: 100 withAll: $x) , '</a><a>') problems collect: [ :each | each rule ])
				asArray
		equals: #( 'well-formed' ).
	self assert: (validator validate: small) isValid.
	self assert: validator retention size isZero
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
XSAssertionTest >> testNoRoomForTheAttributes [
	"The assertion about attributes has its answer, wherever the room ends."

	| validator source reports |
	source := '<r p="1" q="2"><a>x</a></r>'.
	validator := XSValidator on: self listSchema.
	0 to: 8 do: [ :limit |
			validator retention limit: limit.
			reports := {
				           (validator validate: source).
				           (validator validateTree: (XMLDOMParser parse: source)) }.
			reports do: [ :each |
					self assert: (each problems collect: [ :problem | problem rule ]) asArray equals: (limit < 8
							 ifTrue: [ #( 'resource-limit' ) ]
							 ifFalse: [ #(  ) ]) ] ]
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

{ #category : 'tests - problems' }
XSAssertionTest >> testOpenDefaultOfAnotherType [
	"The default value is right for the declared type, and xsi:type asks for one that cannot check it."

	| schema |
	schema := self schema:
		          self heavyType , '<xs:element name="e" type="xs:int" default="5"/><xs:element name="f" type="xs:int" fixed="5"/>'.
	#( '<e' '<f' ) do: [ :each |
			self
				assert: (self rulesOf: each , ' xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:type="t"/>' in: schema)
				equals: #( 'resource-limit' ) ].
	self
		assert: (self rulesOf: '<f xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:type="t">5</f>' in: schema)
		equals: #( 'resource-limit' )
]

{ #category : 'tests - problems' }
XSAssertionTest >> testOpenSpaces [
	"Nobody knows whether a union keeps the spaces, so nobody knows whether there is a text."

	| schema report |
	#( 'count(b/text()) = 1' 'empty(b/text())' 'exists(b/node())' ) do: [ :each |
			schema := self schema:
				          '<xs:simpleType name="n"><xs:restriction base="xs:token"><xs:assertion test="count(1 to 5000000) gt 0"/></xs:restriction></xs:simpleType>
<xs:simpleType name="u"><xs:union memberTypes="n xs:string"/></xs:simpleType>
<xs:element name="a"><xs:complexType><xs:sequence><xs:element name="b" type="u"/></xs:sequence><xs:assert test="' , each
				          , '"/></xs:complexType></xs:element>'.
			report := schema validate: '<a><b> </b></a>'.
			self assert: report outcome equals: 'undecided'.
			self assert: report problems size equals: 2 ]
]

{ #category : 'tests - problems' }
XSAssertionTest >> testOpenValueInTheSchema [
	"A value in the schema that nobody can check does not make the schema wrong."

	#( '<xs:element name="e" type="t" default="5"/>' '<xs:element name="e" type="t" fixed="5"/>'
	   '<xs:attribute name="e" type="t" fixed="5"/>' '<xs:simpleType name="s"><xs:restriction base="t"><xs:enumeration value="5"/></xs:restriction></xs:simpleType>'
	   '<xs:simpleType name="s"><xs:restriction base="t"><xs:minInclusive value="5"/></xs:restriction></xs:simpleType>' ) do: [ :each |
			self assert: (self schemaRulesOf: self heavyType , each) equals: #( 'resource-limit' ).
			self assertEmpty: (self schemaRulesOf: self heavyType , (each copyReplaceAll: '"5"' with: '"4"')).
			self assert: (self schemaRulesOf: self heavyType , (each copyReplaceAll: '"5"' with: '"x"')) size equals: 1.
			self deny: (self schemaRulesOf: self heavyType , (each copyReplaceAll: '"5"' with: '"x"')) first equals: 'resource-limit' ].
	self
		assert: (self schemaRulesOf:
				 '<xs:simpleType name="t"><xs:restriction base="xs:string"><xs:assertion test="matches(&quot;1&quot;, concat($value, &quot;()\1&quot;))"/></xs:restriction></xs:simpleType><xs:element name="e" type="t" default="a"/>')
		equals: #( 'unsupported' )
]

{ #category : 'tests - problems' }
XSAssertionTest >> testOpenValueIsNoMissingKey [
	"An open value can be the ID or the key that another element asks for."

	| schema |
	schema := self schema:
		          '<xs:simpleType name="i"><xs:restriction base="xs:ID"><xs:assertion test="count(1 to 5000000) gt 0"/></xs:restriction></xs:simpleType>
<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="a" maxOccurs="9"><xs:complexType><xs:attribute name="id" type="i"/><xs:attribute name="ref" type="xs:IDREF"/><xs:attribute name="key" type="xs:string"/></xs:complexType></xs:element></xs:sequence></xs:complexType>
<xs:key name="k"><xs:selector xpath="a"/><xs:field xpath="@id"/></xs:key><xs:keyref name="q" refer="k"><xs:selector xpath="a"/><xs:field xpath="@key"/></xs:keyref></xs:element>'.
	self assert: (self rulesOf: '<r><a id="x" ref="x" key="x"/></r>' in: schema) equals: #( 'resource-limit' )
]

{ #category : 'tests - problems' }
XSAssertionTest >> testOpenValueIsNotAskedFor [
	"An assertion that does not use the open value has its answer."

	#( 'string(b) = "5"' 'string(@c) = "5"' 'count(b) = 1' 'b/text() = "5"' ) do: [ :each |
			self
				assert: (self rulesOf: '<a c=" 5 "><b> 5 </b></a>' in: (self schemaWithOpenValues: each type: 't')) asArray
				equals: #( 'resource-limit' 'resource-limit' ) ]
]

{ #category : 'tests - problems' }
XSAssertionTest >> testOpenValueLeavesOuterAssertionOpen [
	"Nobody knows whether the value of b or @c is right. So nobody knows the answer of an assertion that uses it."

	#( 'b lt 10' 'b eq 5' 'data(b) instance of xs:int' '@c lt 10' 'sum((b, @c)) = 10' 'not(b = 6)' ) do: [ :each |
			| report |
			report := (self schemaWithOpenValues: each type: 't') validate: '<a c="5"><b>5</b></a>'.
			self assert: report outcome equals: 'undecided'.
			self
				assert: (report problems collect: [ :problem | problem rule ]) asArray
				equals: #( 'resource-limit' 'resource-limit' 'resource-limit' ) ].
	self assertEmpty: (self rulesOf: '<a c="4"><b>4</b></a>' in: (self schemaWithOpenValues: 'b lt 10 and @c lt 10' type: 't'))
]

{ #category : 'tests - problems' }
XSAssertionTest >> testOpenValueOfAUnion [
	"Nobody knows which member reads the value, so the spaces stay open too."

	#( 'string(b) = "5"' 'string(@c) = "5"' 'b/text() = "5"' 'b = 5' ) do: [ :each |
			| report |
			report := (self schemaWithOpenValues: each type: 'u') validate: '<a c="5"><b>5</b></a>'.
			self assert: report outcome equals: 'undecided'.
			self assert: report problems size equals: 3 ]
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
XSAssertionTest >> testStringOfAnAttribute [
	"The type of an attribute removes spaces before an assertion sees the string."

	| schema |
	schema := self schema:
		          '<xs:element name="r"><xs:complexType><xs:attribute name="a" type="xs:int"/><xs:attribute name="b" type="xs:string"/><xs:assert test="string(@a) = &quot;1&quot; and string(@b) = &quot; 1 &quot;"/></xs:complexType></xs:element>'.
	self assertEmpty: (self rulesOf: '<r a=" 1 " b=" 1 "/>' in: schema)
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

{ #category : 'tests - complex types' }
XSAssertionTest >> testTypeOfAUnionValue [
	"The type of an element or attribute is the declared union, and the type of its value is that of the member."

	#( 'not(b instance of element(b, xs:string))' 'not(@c instance of attribute(c, xs:string))'
	   'b instance of element(b, xs:anySimpleType)' '@c instance of attribute(c, xs:anySimpleType)'
	   'data(b) instance of xs:string' 'data(@c) instance of xs:string' ) do: [ :each |
		self assertEmpty: (self rulesOf: '<a c="x"><b>x</b></a>' in: (self schemaWithOpenValues: each type: 'u')) ]
]

{ #category : 'tests - problems' }
XSAssertionTest >> testTypeOfAnOpenAttribute [
	"The declaration gives the type, also when nobody knows whether the value is right."

	#( '@c instance of attribute(c, xs:int)' 'exists(attribute::attribute(c, xs:int))' 'exists(@c[. instance of attribute(*, xs:int)])'
	   'not(@c instance of attribute(c, xs:untypedAtomic))' 'not(@c instance of attribute(c, xs:date))'
	   'b instance of element(b, xs:int)' ) do: [ :each |
			| schema |
			schema := self schemaWithOpenValues: each type: 't'.
			self assertEmpty: (self rulesOf: '<a c="4"><b>4</b></a>' in: schema).
			self assert: (self rulesOf: '<a c="5"><b>5</b></a>' in: schema) asArray equals: #( 'resource-limit' 'resource-limit' ) ].
	self
		assertCollection:
		(self rulesOf: '<a c="5"><b>5</b></a>' in: (self schemaWithOpenValues: 'not(@c instance of attribute(c, xs:int))' type: 't'))
		hasSameElements: #( 'resource-limit' 'cvc-assertion' 'resource-limit' )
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
XSAssertionTest >> testValueOfTheOwnElement [
	"The value of the element is its content, whatever way leads to the element."

	#( '.' 'self::a' 'self::node()' '(self::a)[1]' '@v/..' 'string(self::a)' 'string(@v/..)' 'root(@v)' 'string(root(@v))'
	   'root(.)' ) do: [ :each |
			| schema |
			schema := self schema:
				          ('<xs:element name="a"><xs:complexType mixed="true"><xs:sequence><xs:element name="b" type="xs:string"/></xs:sequence><xs:attribute name="v"/><xs:assert test="{1} = &quot;x&quot;"/></xs:complexType></xs:element>'
					           format: { each }).
			self assertEmpty: (self rulesOf: '<a v="1"><b>x</b></a>' in: schema).
			self assert: (self rulesOf: '<a v="1"><b>y</b></a>' in: schema) equals: #( 'cvc-assertion' ) ]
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
