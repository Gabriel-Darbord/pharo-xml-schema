"
I make a complex type from an element complexType with the rules of XML Schema 1.1: open content, default attributes, and groups all that an extension makes longer.
"
Class {
	#name : 'XSComplexTypeBuilder11',
	#superclass : 'XSComplexTypeBuilder',
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'cos-ct-extends.1.5' }
XSComplexTypeBuilder11 >> add: anExtension toExtension: aType [

	| base |
	base := anExtension baseType.
	anExtension attributeUses do: [ :use |
			((base attributeUses includesKey: use name) or: [ aType attributeUses includesKey: use name ]) ifFalse: [
				aType attributeUses at: use name put: use ] ].
	anExtension attributeWildcard ifNotNil: [ :wildcard |
		aType attributeWildcard: (aType attributeWildcard ifNil: [ wildcard ] ifNotNil: [ :known | wildcard unionWith: known ]) ].
	anExtension openContent ifNotNil: [ :open |
			aType openContent:
				(aType openContent ifNil: [ open ] ifNotNil: [ :known | open withWildcard: (open wildcard unionWith: known wildcard) ]) ].
	(anExtension ownParticle isNil and: [ aType particle isNotNil ]) ifTrue: [ ^ self ].
	aType particle: (aType particle
			 ifNil: [
					 anExtension isMixed ifTrue: [ aType isMixed: true ].
					 self orEmptyText: anExtension ownParticle isMixed: anExtension isMixed ]
			 ifNotNil: [ :known | self extend: known with: anExtension ownParticle isMixed: anExtension isMixed ])
]

{ #category : 'complex content' }
XSComplexTypeBuilder11 >> addContentOf: aNode isMixed: aBoolean to: aType [
	"See the mapping rules for the content type in section 3.4.2.3 of the standard."

	| base own |
	base := aType baseType.
	own := self particleOf: aNode.
	aType ownParticle: own.
	aType isMixed: aBoolean.
	(aType derivation = 'restriction' or: [ base particle isNil ])
		ifTrue: [ aType particle: (self orEmptyText: own isMixed: aBoolean) ]
		ifFalse: [
				aType openContent: base openContent.
				own isNil & aBoolean not ifTrue: [ aType isMixed: base isMixed ].
				aType particle: (self extend: base particle with: own isMixed: aBoolean) ].
	self addOpenContentOf: aNode to: aType
]

{ #category : 'building' }
XSComplexTypeBuilder11 >> addOpenContentOf: aNode to: aType [

	| node mode wildcard |
	node := aNode childNamed: 'openContent'.
	node ifNil: [
			node := aNode document defaultOpenContent ifNil: [ ^ self ].
			(aType particle isNil and: [ (node flagAt: 'appliesToEmpty') not ]) ifTrue: [ ^ self ] ].
	mode := node at: 'mode' ifAbsent: [ 'interleave' ].
	mode = 'none' = (node childNamed: 'any') isNil ifFalse: [
			^ builder
				  problem: (mode = 'none'
						   ifTrue: [ 'src-ct.4' ]
						   ifFalse: [ 'src-ct.3' ])
				  reason: 'The element openContent needs the element any, unless its mode is none'
				  node: node ].
	mode = 'none' ifTrue: [ ^ self ].
	wildcard := builder wildcardFrom: (node childNamed: 'any').
	aType openContent ifNotNil: [ :inherited | wildcard := wildcard unionWith: inherited wildcard ].
	aType particle ifNil: [ aType particle: (XSParticle on: XSSequence new) ].
	aType openContent: (XSOpenContent mode: mode wildcard: wildcard)
]

{ #category : 'attributes' }
XSComplexTypeBuilder11 >> attributeGroupFrom: aNode named: anXSName [
	"A group that needs itself has the attributes of all groups that it leads to."

	| nodes group |
	nodes := self groupNodesFrom: aNode.
	(nodes allButFirst includes: aNode) ifFalse: [ ^ super attributeGroupFrom: aNode named: anXSName ].
	group := XSAttributeGroup new.
	group name: anXSName.
	nodes asSet do: [ :node |
			node contents do: [ :each |
					each localName = 'attribute' ifTrue: [ self addAttribute: each to: group ].
					each localName = 'anyAttribute' ifTrue: [ self addWildcard: (builder wildcardFrom: each) to: group at: each ] ] ].
	^ group
]

{ #category : 'building' }
XSComplexTypeBuilder11 >> checkMixedOf: aNode [

	| simple complex |
	simple := aNode childNamed: 'simpleContent'.
	(simple isNotNil and: [ aNode flagAt: 'mixed' ]) ifTrue: [
		builder problem: 'src-ct.1' reason: 'A type with simpleContent cannot be mixed' node: aNode ].
	complex := (aNode childNamed: 'complexContent') ifNil: [ ^ self ].
	((aNode has: 'mixed') and: [ (complex has: 'mixed') and: [ (aNode flagAt: 'mixed') ~= (complex flagAt: 'mixed') ] ]) ifTrue: [
			builder
				problem: 'src-ct.5'
				reason: 'The attribute mixed of complexContent says something else than that of complexType'
				node: complex ]
]

{ #category : 'building' }
XSComplexTypeBuilder11 >> extend: aBase with: aParticle isMixed: aBoolean [
	"Answer the particle of a type that adds aParticle to aBase. Two groups all become one."

	| own |
	(aParticle isNil and: [ aBoolean not or: [ aBase kind = 'all' ] ]) ifTrue: [ ^ aBase ].
	own := self orEmptyText: aParticle isMixed: aBoolean.
	^ (aBase kind = 'all' and: [ own kind = 'all' ])
		  ifTrue: [ XSParticle on: (XSAll of: aBase term particles , own term particles) from: own min to: 1 ]
		  ifFalse: [
				  XSParticle on: (XSSequence of: {
							   aBase.
							   own }) ]
]

{ #category : 'cos-ct-extends.1.5' }
XSComplexTypeBuilder11 >> extensionFor: aType [
	"Answer a type that has everything that the extensions between aType and its first type add. The first type is the one under anyType."

	| types first result |
	types := OrderedCollection new.
	first := aType.
	[ first baseType isAnyType or: [ first baseType isSimpleType ] ] whileFalse: [
			first derivation = 'extension' ifTrue: [ types addFirst: first ].
			first := first baseType ].
	result := first copy
		          name: nil;
		          attributeUses: first attributeUses copy;
		          contentModel: nil;
		          yourself.
	types do: [ :each | self add: each toExtension: result ].
	result particle ifNotNil: [ :particle |
		particle kind = 'all' ifFalse: [ result contentModel: (XSMergedModel for: particle open: result openContent) ] ].
	^ result
]

{ #category : 'building' }
XSComplexTypeBuilder11 >> groupNodesFrom: aNode [
	"Answer aNode and the definitions of all groups of attributes that it leads to. When a definition leads to itself, it stands there twice."

	| result waiting |
	result := OrderedCollection with: aNode.
	waiting := OrderedCollection with: aNode.
	[ waiting isEmpty ] whileFalse: [
			(waiting removeFirst childrenNamed: 'attributeGroup') do: [ :each |
					| definition |
					definition := (builder definitionsOf: 'attributeGroup')
						              at: (each document resolve: (each at: 'ref' ifAbsent: [ '' ]) at: each)
						              ifAbsent: [ nil ].
					definition ifNotNil: [
							definition := builder definitionFor: each from: definition.
							(result includes: definition node)
								ifTrue: [ definition node == aNode ifTrue: [ result add: aNode ] ]
								ifFalse: [
										result add: definition node.
										waiting add: definition node ] ] ] ].
	^ result
]

{ #category : 'building' }
XSComplexTypeBuilder11 >> orEmptyText: aParticle isMixed: aBoolean [
	"Mixed content without elements has an empty sequence for a particle."

	^ (aParticle isNil and: [ aBoolean ])
		  ifTrue: [ XSParticle on: XSSequence new ]
		  ifFalse: [ aParticle ]
]

{ #category : 'simple content' }
XSComplexTypeBuilder11 >> restrictedContentOf: aType from: aNode [
	"A restriction makes a new simple type, and none can restrict anySimpleType."

	((aNode childNamed: 'simpleType') isNil and: [ aType simpleContent isNotNil and: [ aType simpleContent isSpecial ] ]) ifTrue: [
			builder
				problem: 'cos-st-restricts.1.1'
				reason: ('The content of {1} has {2}, which cannot be restricted' format: {
							 aType label.
							 aType simpleContent label })
				node: aNode ].
	^ super restrictedContentOf: aType from: aNode
]

{ #category : 'building' }
XSComplexTypeBuilder11 >> typeAttributesFrom: aNode [
	"The schema document can name a group whose attributes all its complex types get."

	| group name type |
	group := super typeAttributesFrom: aNode.
	name := aNode document defaultAttributes ifNil: [ ^ group ].
	type := aNode.
	[ type localName = 'complexType' ] whileFalse: [ type := type parent ].
	((type has: 'defaultAttributesApply') and: [ (type flagAt: 'defaultAttributesApply') not ]) ifTrue: [ ^ group ].
	(builder componentNamed: name kind: 'attributeGroup' at: aNode document root) ifNotNil: [ :default |
		self add: default to: group at: type ].
	^ group
]

{ #category : 'accessing' }
XSComplexTypeBuilder11 >> typeClass [

	^ XSComplexType11
]

{ #category : 'building' }
XSComplexTypeBuilder11 >> typeFrom: aNode named: anXSName [

	| type holder |
	self checkMixedOf: aNode.
	type := super typeFrom: aNode named: anXSName.
	holder := (aNode childNamed: 'simpleContent') ifNil: [ aNode childNamed: 'complexContent' ].
	holder := holder ifNil: [ aNode ] ifNotNil: [ holder contents first ].
	type assertions: (builder assertionsFrom: (holder childrenNamed: 'assert')).
	^ type
]
