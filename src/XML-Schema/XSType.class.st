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
XSType >> baseType [
	"The type I derive from. The type anyType is its own base type."

	^ baseType
]

{ #category : 'accessing' }
XSType >> baseType: aType [

	baseType := aType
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

{ #category : 'initialization' }
XSType >> initialize [

	super initialize.
	final := #(  )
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
XSType >> isSimpleType [

	^ false
]

{ #category : 'accessing' }
XSType >> label [
	"A name for messages to people."

	^ name ifNil: [ 'an anonymous type' ] ifNotNil: [ 'the type ' , name localName ]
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

{ #category : 'printing' }
XSType >> printOn: aStream [

	super printOn: aStream.
	name ifNotNil: [
			aStream
				nextPut: $(;
				print: name;
				nextPut: $) ]
]
