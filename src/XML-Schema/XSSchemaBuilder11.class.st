"
I build the components of a schema with the rules of XML Schema 1.1.
"
Class {
	#name : 'XSSchemaBuilder11',
	#superclass : 'XSSchemaBuilder',
	#instVars : [
		'names'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'building' }
XSSchemaBuilder11 >> alternativeFrom: aNode [
	"Answer nil when aNode is wrong."

	| children condition type |
	children := aNode contents asArray.
	(aNode has: 'type') = children isNotEmpty ifTrue: [
			self
				problem: 'src-type-alternative'
				reason: 'An alternative needs either the attribute type or one child with a type'
				node: aNode.
			^ nil ].
	(aNode has: 'test') ifTrue: [ condition := (self conditionFrom: aNode) ifNil: [ ^ nil ] ].
	type := (self typeNamedOrIn: aNode) ifNil: [ ^ nil ].
	^ XSTypeAlternative condition: condition type: type
]

{ #category : 'building' }
XSSchemaBuilder11 >> assertionFrom: aNode [

	^ (self expressionFrom: aNode variables: #( 'value' )) ifNotNil: [ :expression | XSAssertion on: expression ]
]

{ #category : 'building' }
XSSchemaBuilder11 >> assertionsFrom: aCollection [

	^ aCollection asArray collect: [ :each | self assertionFrom: each ] thenReject: [ :each | each isNil ]
]

{ #category : 'declarations' }
XSSchemaBuilder11 >> attributeFrom: aNode named: anXSName [

	^ (super attributeFrom: aNode named: anXSName)
		  isInheritable: (aNode flagAt: 'inheritable');
		  yourself
]

{ #category : 'declarations' }
XSSchemaBuilder11 >> attributeUseFrom: aNode [
	"The use says whether it is inheritable. Else the declaration that it refers to counts."

	^ (super attributeUseFrom: aNode) ifNotNil: [ :use |
			  use
				  isInheritable: ((aNode has: 'inheritable')
						   ifTrue: [ aNode flagAt: 'inheritable' ]
						   ifFalse: [ use declaration isInheritable ]);
				  yourself ]
]

{ #category : 'declarations' }
XSSchemaBuilder11 >> checkAttributeUse: aNode [

	super checkAttributeUse: aNode.
	((aNode has: 'fixed') and: [ (aNode at: 'use') = 'prohibited' ]) ifTrue: [
		self problem: 'src-attribute.5' reason: 'A prohibited attribute cannot have a fixed value' node: aNode ].
	((aNode has: 'ref') and: [ aNode has: 'targetNamespace' ]) ifTrue: [
		self problem: 'src-attribute.3.2' reason: 'A reference to an attribute cannot have a target namespace' node: aNode ].
	self checkTargetNamespaceOf: aNode rule: 'src-attribute.6'
]

{ #category : 'wildcards' }
XSSchemaBuilder11 >> checkDisallowedNamesOf: aConstraint at: aNode [
	"A wildcard cannot leave out a name of a namespace that it does not allow at all."

	(aConstraint disallowedNames reject: [ :each | aConstraint allows: each namespace ]) do: [ :each |
			self
				problem: 'w-props-correct.4'
				reason: ('The wildcard leaves out the name {1}, but it does not allow its namespace' format: { each })
				node: aNode ]
]

{ #category : 'building' }
XSSchemaBuilder11 >> checkTargetNamespaceOf: aNode rule: aRule [
	"A local declaration can only take another target namespace than its schema document when it restricts what another type declares."

	(aNode has: 'targetNamespace') ifFalse: [ ^ self ].
	(aNode has: 'name') ifFalse: [
		self problem: aRule , '.1' reason: 'Only a declaration with a name can have the attribute targetNamespace' node: aNode ].
	(aNode has: 'form') ifTrue: [
		self problem: aRule , '.2' reason: 'The attributes form and targetNamespace exclude each other' node: aNode ].
	((aNode at: 'targetNamespace') = aNode document targetNamespace or: [ self isInRestriction: aNode ]) ifFalse: [
			self
				problem: aRule , '.3'
				reason:
				'Only a declaration in the restriction of another type than anyType can have a target namespace that is not the one of the schema'
				node: aNode ]
]

{ #category : 'accessing' }
XSSchemaBuilder11 >> checkerClass [

	^ XSSchemaChecker11
]

{ #category : 'accessing' }
XSSchemaBuilder11 >> complexTypeBuilderClass [

	^ XSComplexTypeBuilder11
]

{ #category : 'building' }
XSSchemaBuilder11 >> conditionFrom: aNode [
	"Answer the condition of an alternative. The standard names a small part of XPath that every processor has to know there. This library knows no more than this part, and says so."

	^ (self expressionFrom: aNode variables: #(  )) ifNotNil: [ :expression |
			  expression isInAlternativeProfile
				  ifTrue: [ expression ]
				  ifFalse: [
						  self
							  problem: XSProblem unsupportedRule
							  reason: ('The condition {1} uses more than the part of XPath that is supported for type alternatives' format:
									   { expression source printString })
							  node: aNode.
						  nil ] ]
]

{ #category : 'building' }
XSSchemaBuilder11 >> constraint: aConstraint without: aString at: aNode [

	| words result |
	words := aString substrings.
	result := aConstraint disallowing:
		          ((words reject: [ :each | each beginsWith: '##' ]) collect: [ :each | aNode document resolve: each at: aNode ]).
	(words includes: '##defined') ifTrue: [
			result := result withoutDefined: (self namesOf: (aNode localName = 'anyAttribute'
						            ifTrue: [ 'attribute' ]
						            ifFalse: [ 'element' ])) ].
	(words includes: '##definedSibling') ifTrue: [ result := result withoutSiblings ].
	^ result
]

{ #category : 'resolving' }
XSSchemaBuilder11 >> does: aNode see: aNamespace [
	"The attributes such as xsi:type need no import."

	^ aNamespace = XSName instanceNamespace or: [ super does: aNode see: aNamespace ]
]

{ #category : 'declarations' }
XSSchemaBuilder11 >> elementFrom: aNode named: anXSName [

	| element nodes |
	element := super elementFrom: aNode named: anXSName.
	nodes := (aNode childrenNamed: 'alternative') asArray.
	nodes ifNotEmpty: [ self later: [ element typeTable: (self typeTableOf: element from: nodes) ] ].
	^ element
]

{ #category : 'building' }
XSSchemaBuilder11 >> expressionFrom: aNode variables: aCollection [
	"Answer the expression in the attribute test of aNode. When it is wrong or not supported, note the problem and answer nil."

	^ [ XSExpression on: (aNode literalAt: 'test') in: (self pathContextOf: aNode) variables: aCollection ]
		  on: XSExpressionProblem
		  do: [ :problem |
				  self problem: (problem openRule ifNil: [ 'xpath-valid' ]) reason: problem messageText node: aNode.
				  nil ]
]

{ #category : 'testing' }
XSSchemaBuilder11 >> forbidsManyIdentifiers [

	^ false
]

{ #category : 'identity constraints' }
XSSchemaBuilder11 >> identityConstraintFrom: aNode named: anXSName [

	(aNode childNamed: 'selector') ifNil: [
			self problem: 'src-identity-constraint.2' reason: 'An identity constraint with a name needs a selector' node: aNode.
			^ nil ].
	(aNode localName = 'keyref' and: [ (aNode has: 'refer') not ]) ifTrue: [
			self problem: 'src-identity-constraint.3' reason: 'A keyref needs the attribute refer' node: aNode.
			^ nil ].
	^ super identityConstraintFrom: aNode named: anXSName
]

{ #category : 'identity constraints' }
XSSchemaBuilder11 >> identityConstraintsFrom: aNode [

	^ ((aNode children asArray select: [ :each | #( 'unique' 'key' 'keyref' ) includes: each localName ]) collect: [ :each |
			   (each has: 'ref')
				   ifTrue: [ self referredConstraintOf: each ]
				   ifFalse: [
						   (each has: 'name')
							   ifTrue: [
							   self componentOf: ((self definitionsOf: 'identityConstraint') at: (aNode document nameFor: (each at: 'name'))) ]
							   ifFalse: [
									   self
										   problem: 'src-identity-constraint.1'
										   reason: 'An identity constraint needs a name or the attribute ref'
										   node: each.
									   nil ] ] ]) reject: [ :each | each isNil ]
]

{ #category : 'initialization' }
XSSchemaBuilder11 >> initialize [

	super initialize.
	names := Dictionary new
]

{ #category : 'particles' }
XSSchemaBuilder11 >> innerParticleFrom: aNode [
	"In version 1.1 the group all can have another group all in it, by a reference that counts once."

	| particle isInAll |
	particle := (self particleFrom: aNode) ifNil: [ ^ nil ].
	particle term isModelGroup ifFalse: [ ^ particle ].
	isInAll := aNode parent localName = 'all'.
	isInAll = (particle kind = 'all') ifFalse: [
			self
				problem: (isInAll
						 ifTrue: [ 'cos-all-limited.2' ]
						 ifFalse: [ 'cos-all-limited.1' ])
				reason: (isInAll
						 ifTrue: [ 'The group all can only have elements, wildcards and other groups all in it' ]
						 ifFalse: [ 'The group all has to be the whole content of a type, or be in another group all' ])
				node: aNode ].
	(isInAll and: [ particle occursOnce not ]) ifTrue: [
		self problem: 'cos-all-limited.1.3' reason: 'A group all in another one has to occur once' node: aNode ].
	^ particle
]

{ #category : 'building' }
XSSchemaBuilder11 >> isInRestriction: aNode [
	"Answer whether the nearest complex type around aNode restricts another type than anyType."

	| node restriction |
	node := aNode parent.
	[ node isNil or: [ node localName = 'complexType' ] ] whileFalse: [
			node localName = 'restriction' ifTrue: [ restriction := node ].
			node := node parent ].
	^ node isNotNil and: [
			  restriction isNotNil and: [
				  (aNode document resolve: (restriction at: 'base' ifAbsent: [ ^ false ]) at: restriction) ~= (XSName schema: 'anyType') ] ]
]

{ #category : 'substitution groups' }
XSSchemaBuilder11 >> isPossibleSubstitute: anElement [
	"An abstract element belongs to the substitution group, so it counts for the checks of a content model."

	^ true
]

{ #category : 'particles' }
XSSchemaBuilder11 >> localElementFrom: aNode [

	((aNode has: 'ref') and: [ aNode has: 'targetNamespace' ]) ifTrue: [
		self problem: 'src-element.2.2' reason: 'A reference to an element cannot have a target namespace' node: aNode ].
	self checkTargetNamespaceOf: aNode rule: 'src-element.4'.
	^ super localElementFrom: aNode
]

{ #category : 'declarations' }
XSSchemaBuilder11 >> localNameOf: aNode ifQualified: aBoolean [

	^ (aNode at: 'targetNamespace')
		  ifNil: [ super localNameOf: aNode ifQualified: aBoolean ]
		  ifNotNil: [ :namespace | XSName namespace: namespace localName: (aNode at: 'name' ifAbsent: [ '' ]) ]
]

{ #category : 'particles' }
XSSchemaBuilder11 >> modelGroupFrom: aNode [
	"The particles of a group all in another one are taken instead of it. This means the same."

	| group |
	group := super modelGroupFrom: aNode.
	group kind = 'all' ifTrue: [
			group particles: (group particles flatCollect: [ :each |
						 each kind = 'all'
							 ifTrue: [ each term particles ]
							 ifFalse: [ { each } ] ]) ].
	^ group
]

{ #category : 'accessing' }
XSSchemaBuilder11 >> namesOf: aKind [
	"The names of all global components of a kind."

	^ names at: aKind ifAbsentPut: [ (self definitionsOf: aKind) keys asSet ]
]

{ #category : 'building' }
XSSchemaBuilder11 >> namespaceConstraintClass [

	^ XSNamespaceConstraint11
]

{ #category : 'building' }
XSSchemaBuilder11 >> pathContextOf: aNode [

	^ aNode context withElementNamespace: (self xpathNamespaceFor: aNode)
]

{ #category : 'redefining' }
XSSchemaBuilder11 >> problemOf: aGroup asRestrictionOf: anotherGroup [

	^ aGroup isModelGroupDefinition
		  ifTrue: [
				  (XSContentRestriction new
					   builder: self;
					   type: (self typeWithContentOf: aGroup) base: (self typeWithContentOf: anotherGroup);
					   yourself) problem ]
		  ifFalse: [ super problemOf: aGroup asRestrictionOf: anotherGroup ]
]

{ #category : 'building' }
XSSchemaBuilder11 >> referredConstraintOf: aNode [
	"Answer the identity constraint that aNode refers to, or nil."

	((aNode has: 'name') or: [ (aNode has: 'refer') or: [ aNode contents isNotEmpty ] ]) ifTrue: [
			self
				problem: 'src-identity-constraint.4'
				reason: 'A reference to an identity constraint has no name, no fields and no selector of its own'
				node: aNode.
			^ nil ].
	^ (self componentNamed: (aNode at: 'ref') kind: 'identityConstraint' at: aNode) ifNotNil: [ :found |
			  found elementName = aNode localName
				  ifTrue: [ found ]
				  ifFalse: [
						  self
							  problem: 'src-identity-constraint.5'
							  reason: ('{1} is a {2}, and not a {3}' format: {
										   found name.
										   found elementName.
										   aNode localName })
							  node: aNode.
						  nil ] ]
]

{ #category : 'finding' }
XSSchemaBuilder11 >> reportCircular: aDefinition [
	"In version 1.1 a group of attributes may need itself."

	aDefinition kind = 'attributeGroup' ifFalse: [ super reportCircular: aDefinition ]
]

{ #category : 'accessing' }
XSSchemaBuilder11 >> simpleTypeBuilderClass [

	^ XSSimpleTypeBuilder11
]

{ #category : 'building' }
XSSchemaBuilder11 >> typeNamedOrIn: aNode [

	(aNode has: 'type') ifTrue: [ ^ self componentNamed: (aNode at: 'type') kind: 'type' at: aNode ].
	(aNode childNamed: 'simpleType') ifNotNil: [ :child | ^ simpleTypeBuilder typeFrom: child named: nil ].
	^ complexTypeBuilder typeFrom: (aNode childNamed: 'complexType') named: nil
]

{ #category : 'building' }
XSSchemaBuilder11 >> typeTableOf: anElement from: anArray [

	| all last |
	(anArray allButLast reject: [ :each | each has: 'test' ]) do: [ :each |
		self problem: 'src-element.5' reason: 'Only the last alternative can be without the attribute test' node: each ].
	all := anArray collect: [ :each | self alternativeFrom: each ] thenReject: [ :each | each isNil ].
	last := (all isNotEmpty and: [ all last condition isNil ])
		        ifTrue: [ all last ]
		        ifFalse: [ XSTypeAlternative condition: nil type: (self typeOf: anElement) ].
	^ XSTypeTable of: (all select: [ :each | each condition isNotNil ]) default: last
]

{ #category : 'redefining' }
XSSchemaBuilder11 >> typeWithContentOf: aGroup [
	"The comparison of contents works with types."

	^ XSComplexType11 new
		  particle: (XSParticle on: aGroup group);
		  baseType: self builtInTypes anyType;
		  yourself
]

{ #category : 'accessing' }
XSSchemaBuilder11 >> version [

	^ XSVersion11 instance
]

{ #category : 'particles' }
XSSchemaBuilder11 >> wildcardFrom: aNode [

	| wildcard constraint |
	((aNode has: 'namespace') and: [ aNode has: 'notNamespace' ]) ifTrue: [
		self problem: 'src-wildcard' reason: 'The attributes namespace and notNamespace exclude each other' node: aNode ].
	wildcard := super wildcardFrom: aNode.
	constraint := (aNode has: 'notNamespace')
		              ifTrue: [ XSNamespaceConstraint11 allBut: (self namespacesIn: (aNode at: 'notNamespace') at: aNode) ]
		              ifFalse: [ wildcard constraint ].
	(aNode has: 'notQName') ifTrue: [ constraint := self constraint: constraint without: (aNode at: 'notQName') at: aNode ].
	self checkDisallowedNamesOf: constraint at: aNode.
	^ wildcard
		  constraint: constraint;
		  yourself
]

{ #category : 'building' }
XSSchemaBuilder11 >> xpathNamespaceFor: aNode [
	"Answer the namespace that names of elements without a prefix have in an XPath expression of aNode."

	| value |
	value := aNode at: 'xpathDefaultNamespace' ifAbsent: [ aNode document root at: 'xpathDefaultNamespace' ifAbsent: [ ^ '' ] ].
	value = '##local' ifTrue: [ ^ '' ].
	value = '##targetNamespace' ifTrue: [ ^ aNode document targetNamespace ].
	value = '##defaultNamespace' ifTrue: [ ^ aNode context namespaceForPrefix: '' ].
	^ value
]
