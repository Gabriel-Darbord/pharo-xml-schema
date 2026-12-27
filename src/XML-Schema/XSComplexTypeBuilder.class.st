"
I make a complex type from an element complexType. The section 3.4.2 of the standard tells how: which attributes come from the base type, and which content.
"
Class {
	#name : 'XSComplexTypeBuilder',
	#superclass : 'XSTypeBuilder',
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'building' }
XSComplexTypeBuilder >> add: anAttributeGroup to: aGroup at: aNode [

	anAttributeGroup uses do: [ :each | self addUse: each to: aGroup at: aNode ].
	anAttributeGroup wildcard ifNotNil: [ :wildcard | self addWildcard: wildcard to: aGroup at: aNode ]
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> addAttribute: aNode to: aGroup [

	| use |
	use := (builder attributeUseFrom: aNode) ifNil: [ ^ self ].
	(aNode at: 'use') = 'prohibited' ifFalse: [ self addUse: use to: aGroup at: aNode ]
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> addAttributesOf: aNode to: aType [
	"An extension can bring the same use of an attribute as the base type, when both refer to the same group."

	| own uses base |
	base := aType baseType.
	own := self typeAttributesFrom: aNode.
	uses := base attributeUses copy.
	aType derivation = 'extension'
		ifTrue: [
				own uses do: [ :each |
						(uses at: each name ifAbsent: [ each ]) == each ifFalse: [
							builder
								problem: 'ct-props-correct.4'
								reason: ('The base type has the attribute {1} already' format: { each name })
								node: aNode ] ].
				aType attributeWildcard: (self extend: base attributeWildcard with: own wildcard at: aNode) ]
		ifFalse: [
				(self prohibitedNamesIn: aNode) do: [ :each | uses removeKey: each ifAbsent: [ ] ].
				aType attributeWildcard: own wildcard ].
	own uses do: [ :each | uses at: each name put: each ].
	aType attributeUses: uses
]

{ #category : 'complex content' }
XSComplexTypeBuilder >> addContentOf: aNode isMixed: aBoolean to: aType [
	"Set the content model of aType. aNode holds its particle."

	| base particle |
	base := aType baseType.
	particle := self particleOf: aNode.
	(particle isNil and: [ aBoolean ]) ifTrue: [ particle := XSParticle on: XSSequence new ].
	aType isMixed: aBoolean.
	aType derivation = 'extension' ifTrue: [
			particle ifNil: [
					aType isMixed: base isMixed.
					aType simpleContent: base simpleContent ].
			particle := particle ifNil: [ base particle ] ifNotNil: [
					            base particle ifNil: [ particle ] ifNotNil: [ :first |
							            XSParticle on: (XSSequence of: {
										             first.
										             particle }) ] ] ].
	aType particle: particle
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> addGroup: aNode to: aGroup [

	(builder componentNamed: (aNode at: 'ref') kind: 'attributeGroup' at: aNode) ifNotNil: [ :group |
		self add: group to: aGroup at: aNode ]
]

{ #category : 'simple content' }
XSComplexTypeBuilder >> addSimpleContent: aNode to: aType [

	| base |
	self derive: aType from: aNode.
	base := aType baseType.
	(self allows: base asBaseOfSimpleContent: aNode) ifFalse: [
			builder
				problem: 'src-ct.2'
				reason: ('The definition of {1} cannot be the base of this simpleContent' format: { base label })
				node: aNode.
			^ aType simpleContent: builder builtInTypes string ].
	aType simpleContent: (aNode localName = 'extension'
			 ifTrue: [ base simpleContent ]
			 ifFalse: [ self restrictedContentOf: base from: aNode ])
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> addUse: aUse to: aGroup at: aNode [
	"The uses are a set. So the same use counts once, when several groups bring it."

	(aGroup uses at: aUse name ifAbsent: [ aUse ]) == aUse ifFalse: [
			builder
				problem: (aNode parent localName = 'attributeGroup'
						 ifTrue: [ 'ag-props-correct.2' ]
						 ifFalse: [ 'ct-props-correct.4' ])
				reason: ('The attribute {1} stands twice' format: { aUse name })
				node: aNode ].
	aGroup uses at: aUse name put: aUse
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> addWildcard: aWildcard to: aGroup at: aNode [
	"Several wildcards allow only what all of them allow. The element anyAttribute comes last, and its way to process counts."

	| both |
	aGroup wildcard ifNil: [ ^ aGroup wildcard: aWildcard ].
	both := aNode localName = 'anyAttribute'
		        ifTrue: [ aWildcard intersectionWith: aGroup wildcard ]
		        ifFalse: [ aGroup wildcard intersectionWith: aWildcard ].
	both constraint isExpressible ifFalse: [
		builder problem: 'src-ct.4' reason: 'The intersection of the wildcards has no form in a schema' node: aNode ].
	aGroup wildcard: both
]

{ #category : 'simple content' }
XSComplexTypeBuilder >> allows: aType asBaseOfSimpleContent: aNode [
	"The rule src-ct.2. A type with mixed content that can be empty is allowed too, when a simple type is given for the content."

	aType isSimpleType ifTrue: [ ^ aNode localName = 'extension' ].
	aType hasSimpleContent ifTrue: [ ^ true ].
	^ aNode localName = 'restriction' and: [
		  aType variety = 'mixed' and: [ aType particle isEmptiable and: [ (aNode childNamed: 'simpleType') isNotNil ] ] ]
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> attributeGroupFrom: aNode named: anXSName [

	| group |
	group := self attributesFrom: aNode.
	self checkIdentifiersOf: group uses rule: 'ag-props-correct.3' at: aNode.
	^ group
		  name: anXSName;
		  yourself
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> attributesFrom: aNode [
	"Answer a group with the attributes that aNode has itself or by its references to groups."

	| result |
	result := XSAttributeGroup new.
	aNode contents do: [ :each |
			each localName = 'attribute' ifTrue: [ self addAttribute: each to: result ].
			each localName = 'attributeGroup' ifTrue: [ self addGroup: each to: result ].
			each localName = 'anyAttribute' ifTrue: [ self addWildcard: (builder wildcardFrom: each) to: result at: each ] ].
	^ result
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> checkIdentifiersOf: aDictionary rule: aRule at: aNode [

	(builder forbidsManyIdentifiers and: [ (aDictionary values count: [ :each | each type isDerivedFromID ]) > 1 ]) ifTrue: [
		builder problem: aRule reason: 'Two attributes have the type ID' node: aNode ]
]

{ #category : 'building' }
XSComplexTypeBuilder >> derive: aType from: aNode [
	"Set the base type of aType, with the attributes that come from it. aNode is the element restriction or extension."

	aType derivation: aNode localName.
	aType baseType: ((builder componentNamed: (aNode at: 'base') kind: 'type' at: aNode) ifNil: [ builder builtInTypes anyType ]).
	(aNode parent localName = 'complexContent' and: [ aType baseType isSimpleType ]) ifTrue: [
			builder
				problem: 'src-ct.1'
				reason:
				('The definition of {1} is no complex type, so it cannot be the base of a complexContent' format: { aType baseType label })
				node: aNode.
			aType baseType: builder builtInTypes anyType ].
	self addAttributesOf: aNode to: aType
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> extend: aWildcard with: anotherWildcard at: aNode [
	"Answer the wildcard of a type that extends another one with aWildcard. Both can be nil."

	| union |
	aWildcard ifNil: [ ^ anotherWildcard ].
	anotherWildcard ifNil: [ ^ aWildcard ].
	union := anotherWildcard unionWith: aWildcard.
	union constraint isExpressible ifFalse: [
		builder
			problem: 'cos-aw-union'
			reason: 'The union of the wildcard with that of the base type has no form in a schema'
			node: aNode ].
	^ union
]

{ #category : 'complex content' }
XSComplexTypeBuilder >> particleOf: aNode [
	"Answer the particle of the content that aNode describes, or nil when the content is empty."

	| node |
	node := aNode contents detect: [ :each | #( 'group' 'all' 'choice' 'sequence' ) includes: each localName ] ifNone: [ ^ nil ].
	(node localName ~= 'group' and: [ node contents isEmpty and: [ node localName ~= 'choice' or: [ (node at: 'minOccurs') = '0' ] ] ])
		ifTrue: [ ^ nil ].
	^ builder particleFrom: node
]

{ #category : 'attributes' }
XSComplexTypeBuilder >> prohibitedNamesIn: aNode [

	^ (aNode childrenNamed: 'attribute') asArray select: [ :each | (each at: 'use') = 'prohibited' ] thenCollect: [ :each |
			  (each has: 'ref')
				  ifTrue: [ each document resolve: (each at: 'ref') at: each ]
				  ifFalse: [ builder localNameOf: each ifQualified: each document qualifiesAttributes ] ]
]

{ #category : 'simple content' }
XSComplexTypeBuilder >> restrictedContentOf: aType from: aNode [

	| base facets |
	base := (aNode childNamed: 'simpleType')
		        ifNil: [ aType simpleContent ]
		        ifNotNil: [ :child | builder simpleTypeBuilder typeFrom: child named: nil ].
	facets := aNode contents select: [ :each | (XSFacet named: each localName) isNotNil ].
	facets ifEmpty: [ ^ base ].
	^ builder simpleTypeBuilder restrict: base at: aNode with: facets
]

{ #category : 'building' }
XSComplexTypeBuilder >> typeAttributesFrom: aNode [
	"Answer a group with the attributes that a complex type gets from aNode."

	^ self attributesFrom: aNode
]

{ #category : 'accessing' }
XSComplexTypeBuilder >> typeClass [

	^ XSComplexType
]

{ #category : 'building' }
XSComplexTypeBuilder >> typeFrom: aNode named: anXSName [
	"Answer the complex type that aNode, an element complexType, defines."

	| type document |
	document := aNode document.
	type := self typeClass new
		        name: anXSName;
		        isAbstract: (aNode flagAt: 'abstract');
		        block:
			        (builder derivationsIn: (aNode at: 'block' ifAbsent: [ document blockDefault ]) from: #( 'extension' 'restriction' ));
		        final:
			        (builder derivationsIn: (aNode at: 'final' ifAbsent: [ document finalDefault ]) from: #( 'extension' 'restriction' ));
		        baseType: builder builtInTypes anyType;
		        yourself.
	builder complexTypes add: type -> aNode.
	(aNode childNamed: 'simpleContent') ifNotNil: [ :content |
			self addSimpleContent: content contents first to: type.
			^ type ].
	(aNode childNamed: 'complexContent') ifNotNil: [ :content |
			self derive: type from: content contents first.
			self
				addContentOf: content contents first
				isMixed: ((content has: 'mixed')
						 ifTrue: [ content flagAt: 'mixed' ]
						 ifFalse: [ aNode flagAt: 'mixed' ])
				to: type.
			^ type ].
	self addAttributesOf: aNode to: type.
	self addContentOf: aNode isMixed: (aNode flagAt: 'mixed') to: type.
	^ type
]
