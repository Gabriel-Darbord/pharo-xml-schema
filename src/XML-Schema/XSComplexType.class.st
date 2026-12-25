"
I am a type for elements that have attributes or child elements.

My content is one of three. With a simpleContent it is a value of that simple type. With a particle it is child elements, with text between them when I am mixed. With neither of them it is empty.

My derivation is extension or restriction, and tells how I am made from my base type.
"
Class {
	#name : 'XSComplexType',
	#superclass : 'XSType',
	#instVars : [
		'derivation',
		'block',
		'isAbstract',
		'isMixed',
		'attributeUses',
		'attributeWildcard',
		'simpleContent',
		'particle',
		'contentModel'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSComplexType >> attributeUses [

	^ attributeUses
]

{ #category : 'accessing' }
XSComplexType >> attributeUses: anObject [

	attributeUses := anObject
]

{ #category : 'accessing' }
XSComplexType >> attributeWildcard [

	^ attributeWildcard
]

{ #category : 'accessing' }
XSComplexType >> attributeWildcard: anObject [

	attributeWildcard := anObject
]

{ #category : 'accessing' }
XSComplexType >> attributes [
	"Answer my attribute uses and my wildcard as a group."

	^ XSAttributeGroup new
		  uses: attributeUses;
		  wildcard: attributeWildcard;
		  yourself
]

{ #category : 'accessing' }
XSComplexType >> block [

	^ block
]

{ #category : 'accessing' }
XSComplexType >> block: anObject [

	block := anObject
]

{ #category : 'accessing' }
XSComplexType >> contentModel [
	"The automaton of my content. It is made for the first element of mine in a document."

	^ contentModel ifNil: [ contentModel := XSContentModel for: particle ]
]

{ #category : 'accessing' }
XSComplexType >> derivation [

	^ derivation
]

{ #category : 'accessing' }
XSComplexType >> derivation: anObject [

	derivation := anObject
]

{ #category : 'testing' }
XSComplexType >> hasEmptyContent [

	^ particle isNil and: [ simpleContent isNil ]
]

{ #category : 'initialization' }
XSComplexType >> initialize [

	super initialize.
	derivation := 'restriction'.
	block := #(  ).
	isAbstract := false.
	isMixed := false.
	attributeUses := OrderedDictionary new
]

{ #category : 'testing' }
XSComplexType >> isAbstract [

	^ isAbstract
]

{ #category : 'accessing' }
XSComplexType >> isAbstract: anObject [

	isAbstract := anObject
]

{ #category : 'testing' }
XSComplexType >> isAnyType [

	^ baseType == self
]

{ #category : 'testing' }
XSComplexType >> isComplexType [

	^ true
]

{ #category : 'accessing' }
XSComplexType >> isMixed [

	^ isMixed
]

{ #category : 'accessing' }
XSComplexType >> isMixed: anObject [

	isMixed := anObject
]

{ #category : 'accessing' }
XSComplexType >> particle [

	^ particle
]

{ #category : 'accessing' }
XSComplexType >> particle: anObject [

	particle := anObject
]

{ #category : 'accessing' }
XSComplexType >> simpleContent [

	^ simpleContent
]

{ #category : 'accessing' }
XSComplexType >> simpleContent: anObject [

	simpleContent := anObject
]

{ #category : 'accessing' }
XSComplexType >> variety [
	"The variety of my content: simple, empty, mixed or elementOnly."

	simpleContent ifNotNil: [ ^ 'simple' ].
	particle ifNil: [ ^ 'empty' ].
	^ isMixed
		  ifTrue: [ 'mixed' ]
		  ifFalse: [ 'elementOnly' ]
]
