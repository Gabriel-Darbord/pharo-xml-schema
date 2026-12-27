"
I test the types that an element gets by its attributes.
"
Class {
	#name : 'XSTypeAlternativeTest',
	#superclass : 'XSVersion11TestCase',
	#category : 'XML-Schema-Tests-Version',
	#package : 'XML-Schema-Tests',
	#tag : 'Version'
}

{ #category : 'running' }
XSTypeAlternativeTest >> messages [

	^ self schema:
		  '<xs:element name="r" type="m"><xs:alternative test="@kind=''n''" type="number"/><xs:alternative test="@kind=''n'' or @kind=''t''" type="text"/><xs:alternative test="@kind=''x''" type="xs:error"/></xs:element>
<xs:complexType name="m" mixed="true"><xs:sequence><xs:any minOccurs="0" maxOccurs="2" processContents="lax"/></xs:sequence><xs:attribute name="kind"/><xs:attribute name="size"/></xs:complexType>
<xs:complexType name="number"><xs:complexContent><xs:restriction base="m"><xs:sequence><xs:element name="v" type="xs:int"/></xs:sequence></xs:restriction></xs:complexContent></xs:complexType>
<xs:complexType name="text"><xs:complexContent><xs:restriction base="m"><xs:sequence/><xs:attribute name="size" type="xs:int" default="7"/></xs:restriction></xs:complexContent></xs:complexType>'
]

{ #category : 'running' }
XSTypeAlternativeTest >> schemaWithAlternative: aCondition assert: anExpression [
	"The element b has the type A in any case. An assertion around it looks at it."

	^ self schema:
		  ('<xs:complexType name="A"><xs:simpleContent><xs:extension base="xs:int"><xs:attribute name="a"/><xs:attribute name="x" type="xs:int"/><xs:attribute name="d" type="xs:int" default="3"/></xs:extension></xs:simpleContent></xs:complexType>
<xs:element name="r"><xs:complexType><xs:sequence><xs:element name="b" type="A" default="5" nillable="true"><xs:alternative test="{1}" type="A"/></xs:element></xs:sequence><xs:assert test="{2}"/></xs:complexType></xs:element>'
			   format: {
					   aCondition.
					   anExpression })
]

{ #category : 'running' }
XSTypeAlternativeTest >> slowCondition [
	"With a long attribute a, this needs more work than the limit allows."

	^ ' or ' join: ((1 to: 500) collect: [ :each | '@a = &quot;' , each printString , '&quot;' ])
]

{ #category : 'tests' }
XSTypeAlternativeTest >> testChosenAlternativeAndDefaults [

	| report root |
	root := (XMLDOMParser parse: '<r kind="t"/>') root.
	report := self messages validateTree: root.
	self assert: (report valueOf: root attribute: 'size') equals: 7.
	self assert: (report alternativeOf: root) condition source equals: '@kind=''n'' or @kind=''t'''.
	root := (XMLDOMParser parse: '<r/>') root.
	self assert: ((self messages validateTree: root) alternativeOf: root) condition equals: nil
]

{ #category : 'tests' }
XSTypeAlternativeTest >> testErrorIsFalse [
	"An error in a condition makes it false, and the next alternative has its turn."

	| schema |
	schema := self schema:
		          '<xs:element name="r" type="xs:anySimpleType"><xs:alternative test="xs:int(@n) > 5" type="xs:int"/><xs:alternative type="xs:date"/></xs:element>'.
	self assert: (self typesOf: '<r/>' in: schema) last value equals: 'the type date'
]

{ #category : 'tests' }
XSTypeAlternativeTest >> testExplicitType [
	"The attribute xsi:type has to fit the type that the alternatives chose, and not only the declared one."

	| schema |
	schema := self schema: '<xs:element name="r" type="xs:decimal"><xs:alternative test="@n" type="xs:integer"/></xs:element>'.
	self
		assert: (self
				 rulesOf:
				 '<r xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xs="http://www.w3.org/2001/XMLSchema" xsi:type="xs:int">1</r>'
				 in: schema)
		equals: #(  ).
	schema := self schema:
		          '<xs:element name="r" type="xs:anyType"><xs:alternative test="@n" type="b"/></xs:element><xs:complexType name="b"><xs:attribute name="n"/></xs:complexType><xs:complexType name="c"><xs:attribute name="n"/></xs:complexType>'.
	self assertEmpty: (self rulesOf: '<r xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:type="c"/>' in: schema).
	self
		assert: (self rulesOf: '<r n="1" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:type="c"/>' in: schema)
		equals: #( 'cvc-elt.4.3' )
]

{ #category : 'tests' }
XSTypeAlternativeTest >> testFirstTrueAlternative [

	self assert: (self typesOf: '<r kind="n"><v>1</v></r>' in: self messages) last value equals: 'the type number'.
	self assert: (self typesOf: '<r kind="t"/>' in: self messages) last value equals: 'the type text'.
	self assert: (self typesOf: '<r kind="q"/>' in: self messages) last value equals: 'the type m'.
	self assert: (self typesOf: '<r/>' in: self messages) last value equals: 'the type m'
]

{ #category : 'tests' }
XSTypeAlternativeTest >> testInheritedAttributes [
	"The nearest element with the attribute counts, and an own attribute counts more."

	| schema |
	schema := [ :inheritable |
		          self schema:
			          ('<xs:element name="r"><xs:complexType><xs:sequence><xs:element ref="r" minOccurs="0"/><xs:element name="v" type="xs:anySimpleType" minOccurs="0"><xs:alternative test="@unit=''n''" type="xs:int"/></xs:element></xs:sequence><xs:attribute name="unit" inheritable="{1}"/></xs:complexType></xs:element>'
				           format: { inheritable }) ].
	self assertEmpty: (self rulesOf: '<r unit="n"><v>1</v></r>' in: (schema value: 'true')).
	self assert: (self rulesOf: '<r unit="n"><v>x</v></r>' in: (schema value: 'true')) equals: #( 'cvc-datatype-valid.1.2.1' ).
	self assertEmpty: (self rulesOf: '<r unit="n"><v>x</v></r>' in: (schema value: 'false')).
	self assertEmpty: (self rulesOf: '<r unit="n"><r unit="t"><v>x</v></r></r>' in: (schema value: 'true')).
	self assert: (self rulesOf: '<r unit="n"><r><v>x</v></r></r>' in: (schema value: 'true')) equals: #( 'cvc-datatype-valid.1.2.1' )
]

{ #category : 'tests - schemas' }
XSTypeAlternativeTest >> testInvalidAlternatives [

	| element |
	element := '<xs:element name="r" type="xs:decimal">{1}</xs:element>'.
	self assertEmpty:
		(self schemaRulesOf: (element format: { '<xs:alternative test="@a" type="xs:int"/><xs:alternative type="xs:error"/>' })).
	self
		assert: (self schemaRulesOf: (element format: { '<xs:alternative type="xs:int"/><xs:alternative test="@a" type="xs:int"/>' }))
		equals: #( 'src-element.5' ).
	self
		assert: (self schemaRulesOf: (element format: { '<xs:alternative test="@a" type="xs:string"/>' }))
		equals: #( 'e-props-correct.7' ).
	self assert: (self schemaRulesOf: (element format: { '<xs:alternative test="@a"/>' })) equals: #( 'src-type-alternative' ).
	self assert: (self schemaRulesOf: (element format: { '<xs:alternative test="@" type="xs:int"/>' })) equals: #( 'xpath-valid' )
]

{ #category : 'tests' }
XSTypeAlternativeTest >> testOpenAlternative [
	"When a limit stops the choice of a type, nothing in the element is checked and nothing in it is called wrong."

	| schema large |
	large := String new: 80000 withAll: $x.
	schema := self schema:
		          '<xs:element name="n" type="xs:int"/><xs:element name="r"><xs:complexType><xs:sequence><xs:element name="i" type="xs:anyType"><xs:alternative test="'
		          , self slowCondition
		          ,
		          '" type="xs:int"/></xs:element></xs:sequence><xs:assert test="i lt 10"/><xs:assert test="not(i/n = 1)"/><xs:assert test="count(i) = 1"/></xs:complexType></xs:element>'.
	self
		assert: (self rulesOf: '<r><i a="' , large , '"><n>x</n></i></r>' in: schema) asArray
		equals: #( 'resource-limit' 'resource-limit' 'resource-limit' )
]

{ #category : 'tests - schemas' }
XSTypeAlternativeTest >> testSameNameNeedsSameAlternatives [

	| type |
	type := '<xs:complexType name="t"><xs:sequence><xs:element name="a" type="xs:decimal"><xs:alternative test="@a" type="xs:int"/></xs:element><xs:element name="a" type="xs:decimal"><xs:alternative test="{1}" type="xs:int"/></xs:element></xs:sequence></xs:complexType>'.
	self assertEmpty: (self schemaRulesOf: (type format: { '@a' })).
	self assert: (self schemaRulesOf: (type format: { '@b' })) equals: #( 'cos-element-consistent' )
]

{ #category : 'tests' }
XSTypeAlternativeTest >> testTheTypeCounts [

	self assertEmpty: (self rulesOf: '<r kind="n"><v>1</v></r>' in: self messages).
	self assert: (self rulesOf: '<r kind="n"><v>x</v></r>' in: self messages) equals: #( 'cvc-datatype-valid.1.2.1' ).
	self assert: (self rulesOf: '<r kind="t"><v>1</v></r>' in: self messages) equals: #( 'cvc-complex-type.2.1' ).
	self assert: (self rulesOf: '<r kind="x"/>' in: self messages) equals: #( 'cvc-type.3.1.3' )
]

{ #category : 'tests' }
XSTypeAlternativeTest >> testUnknownTypeLeavesAssertionOpen [
	"Without its type nobody knows the default attributes, the types and the default value of an element."

	| slow start |
	slow := self slowCondition.
	start := '<r><b x="1" a="' , (String new: 80000 withAll: $x) , '"'.
	{
		('b instance of element(b, xs:int)' -> '>5</b>').
		('b/@x instance of attribute(x, xs:int)' -> '>5</b>').
		('exists(b/@d)' -> '>5</b>').
		('b/@d = 3' -> '>5</b>').
		('count(b/@*) = 3' -> '>5</b>').
		('count(b/attribute::node()) = 3' -> '>5</b>').
		('exists(b[@d])' -> '>5</b>').
		('not(nilled(b))' -> '>5</b>').
		('b = 5' -> '>5</b>').
		('b = 5' -> '/>').
		('string(b) = &quot;5&quot;' -> '/>').
		('exists(b/text())' -> '/>').
		('string(.) = &quot;5&quot;' -> '/>').
		('string(b) = &quot;5&quot;' -> ' xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:type="A">5</b>') } do: [ :each |
			self assertEmpty:
				(self rulesOf: '<r><b x="1" a="1"' , each value , '</r>' in: (self schemaWithAlternative: '@a' assert: each key)).
			{
				each key.
				('not(' , each key , ')') } do: [ :expression |
					self
						assert: (self rulesOf: start , each value , '</r>' in: (self schemaWithAlternative: slow assert: expression)) asArray
						equals: #( 'resource-limit' 'resource-limit' ) ] ].
	#( 'count(b) = 1' 'exists(b/@x)' 'name(b/@x) = &quot;x&quot;' 'exists(b[@a][@x])' 'count(b/node()) = 1' 'empty(b/*)' ) do: [
			:each |
			self
				assert: (self rulesOf: start , '>5</b></r>' in: (self schemaWithAlternative: slow assert: each)) asArray
				equals: #( 'resource-limit' ) ]
]

{ #category : 'tests - schemas' }
XSTypeAlternativeTest >> testUnsupportedCondition [
	"The condition is correct XPath, but no processor has to know it here."

	self
		assert:
		(self schemaRulesOf: '<xs:element name="r" type="xs:decimal"><xs:alternative test="count(@*) = 1" type="xs:int"/></xs:element>')
		equals: #( 'unsupported' )
]
