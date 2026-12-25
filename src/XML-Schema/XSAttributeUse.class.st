"
I say how a complex type uses an attribute declaration: whether the attribute is required, and which default or fixed value it has here.
"
Class {
	#name : 'XSAttributeUse',
	#superclass : 'Object',
	#instVars : [
		'declaration',
		'isRequired',
		'constraint'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSAttributeUse >> constraint [
	"The default or fixed value that counts here: my own one, or that of the declaration."

	^ constraint ifNil: [ declaration constraint ]
]

{ #category : 'accessing' }
XSAttributeUse >> constraint: anObject [

	constraint := anObject
]

{ #category : 'accessing' }
XSAttributeUse >> declaration [

	^ declaration
]

{ #category : 'accessing' }
XSAttributeUse >> declaration: anObject [

	declaration := anObject
]

{ #category : 'initialization' }
XSAttributeUse >> initialize [

	super initialize.
	isRequired := false
]

{ #category : 'accessing' }
XSAttributeUse >> isRequired [

	^ isRequired
]

{ #category : 'accessing' }
XSAttributeUse >> isRequired: anObject [

	isRequired := anObject
]

{ #category : 'accessing' }
XSAttributeUse >> name [

	^ declaration name
]

{ #category : 'accessing' }
XSAttributeUse >> ownConstraint [

	^ constraint
]

{ #category : 'printing' }
XSAttributeUse >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self name;
		nextPut: $)
]

{ #category : 'accessing' }
XSAttributeUse >> type [

	^ declaration type
]
