"
I am a type definition of a schema. A type of a schema document can have a name, and a type inside an element or an attribute has none.
"
Class {
	#name : 'XSType',
	#superclass : 'Object',
	#instVars : [
		'name',
		'baseType',
		'final'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSType >> allAssertions [
	"The assertions about an element with my type. Only complex types of version 1.1 have them. Those of a simple type are facets."

	^ #(  )
]

{ #category : 'accessing' }
XSType >> attributeUses [

	self subclassResponsibility
]

{ #category : 'accessing' }
XSType >> attributeWildcard [

	self subclassResponsibility
]

{ #category : 'accessing' }
XSType >> baseType [
	"The type I derive from. The type anyType is its own base type."

	^ baseType
]

{ #category : 'accessing' }
XSType >> baseType: aType [

	baseType := aType
]

{ #category : 'accessing' }
XSType >> block [

	self subclassResponsibility
]

{ #category : 'accessing' }
XSType >> blocksUpTo: aType [
	"Answer what aType and the types between me and aType forbid with their attribute block."

	| result type |
	result := Set new.
	type := self.
	[ type == aType or: [ type isAnyType ] ] whileFalse: [
			type := type baseType.
			result addAll: type block ].
	^ result
]

{ #category : 'accessing' }
XSType >> derivation [
	"How I derive from my base type: one of extension, restriction, list and union."

	self subclassResponsibility
]

{ #category : 'accessing' }
XSType >> derivationsUpTo: aType [
	"Answer the ways of derivation on the path from me up to aType."

	^ (self == aType or: [ self isAnyType ])
		  ifTrue: [ #(  ) ]
		  ifFalse: [ (self baseType derivationsUpTo: aType) copyWith: self derivation ]
]

{ #category : 'accessing' }
XSType >> final [
	"The ways of derivation that I forbid, such as 'extension'."

	^ final
]

{ #category : 'accessing' }
XSType >> final: aCollection [

	final := aCollection
]

{ #category : 'testing' }
XSType >> hasSimpleContent [
	"Answer whether the content of an element of mine is a value."

	^ self simpleContent isNotNil
]

{ #category : 'initialization' }
XSType >> initialize [

	super initialize.
	final := #(  )
]

{ #category : 'testing' }
XSType >> isAbstract [

	self subclassResponsibility
]

{ #category : 'testing' }
XSType >> isAnySimpleType [

	^ false
]

{ #category : 'testing' }
XSType >> isAnyType [

	^ false
]

{ #category : 'testing' }
XSType >> isComplexType [

	^ false
]

{ #category : 'testing' }
XSType >> isDerivedFrom: aType [
	"Answer whether aType is me, or one of the types I derive from."

	| type |
	type := self.
	[ type == aType ] whileFalse: [
			type baseType == type ifTrue: [ ^ false ].
			type := type baseType ifNil: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
XSType >> isDerivedFrom: aType excluding: aCollection [
	"Answer whether an element of the type aType may have me as its type, when the ways of derivation in aCollection are forbidden. These are the rules cos-ct-derived-ok and cos-st-derived-ok."

	self == aType ifTrue: [ ^ true ].
	self isAnyType ifTrue: [ ^ false ].
	(aCollection includes: self derivation) ifTrue: [ ^ false ].
	(self baseType isDerivedFrom: aType excluding: aCollection) ifTrue: [ ^ true ].
	^ self isSimpleType and: [ aType substitutableMembers anySatisfy: [ :each | self isDerivedFrom: each excluding: aCollection ] ]
]

{ #category : 'testing' }
XSType >> isErrorType [
	"Answer whether I am the type xs:error of version 1.1, which no element can have."

	^ false
]

{ #category : 'testing' }
XSType >> isSimpleType [

	^ false
]

{ #category : 'testing' }
XSType >> isSubstitutableFor: aType excluding: aCollection [
	"Answer whether an element may have me as its type where aType is declared, see Validly Substitutable in the standard. aType itself can forbid some ways of derivation too."

	^ self isDerivedFrom: aType excluding: (aType block isEmpty
			   ifTrue: [ aCollection ]
			   ifFalse: [ aCollection , aType block ])
]

{ #category : 'testing' }
XSType >> isUnionType [

	^ false
]

{ #category : 'accessing' }
XSType >> label [
	"A name for messages to people."

	^ name ifNil: [ 'an anonymous type' ] ifNotNil: [ 'the type ' , name localName ]
]

{ #category : 'accessing' }
XSType >> locallyDeclaredTypeOf: anXSName [
	"Answer the type that I or a type from which I derive declares for an element with this name in its content, or nil. Only the complex types of version 1.1 need it."

	^ nil
]

{ #category : 'accessing' }
XSType >> locallyDeclaredTypeOfAttribute: anXSName [
	"Answer the type that I or a type from which I derive declares for an attribute with this name, or nil. Only the complex types of version 1.1 need it."

	^ nil
]

{ #category : 'accessing' }
XSType >> name [
	"My expanded name, or nil when I am defined inside another component."

	^ name
]

{ #category : 'accessing' }
XSType >> name: anXSName [

	name := anXSName
]

{ #category : 'testing' }
XSType >> needsRetainedContent [
	^ false
]

{ #category : 'accessing' }
XSType >> openContent [
	"The elements that I allow besides my content model, an XSOpenContent, or nil. Only version 1.1 has them."

	^ nil
]

{ #category : 'printing' }
XSType >> printOn: aStream [

	super printOn: aStream.
	name ifNotNil: [
			aStream
				nextPut: $(;
				print: name;
				nextPut: $) ]
]

{ #category : 'accessing' }
XSType >> simpleContent [
	"The simple type of the content, or nil when the content is no value."

	self subclassResponsibility
]

{ #category : 'accessing' }
XSType >> substitutableMembers [
	"The types that can stand in my place although they do not derive from me. Only a union has some."

	^ #(  )
]

{ #category : 'accessing' }
XSType >> valueType [
	"The simple type that a default value of an element of mine has to belong to. It is nil for mixed content, where every string is allowed."

	^ self simpleContent
]

{ #category : 'accessing' }
XSType >> variety [

	self subclassResponsibility
]
