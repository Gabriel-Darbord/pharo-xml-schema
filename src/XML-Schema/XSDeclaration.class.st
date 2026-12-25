"
I am the common superclass of the declarations of elements and attributes: a name with a type and perhaps a default or fixed value.
"
Class {
	#name : 'XSDeclaration',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'constraint',
		'isGlobal'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSDeclaration >> constraint [

	^ constraint
]

{ #category : 'accessing' }
XSDeclaration >> constraint: anObject [

	constraint := anObject
]

{ #category : 'initialization' }
XSDeclaration >> initialize [

	super initialize.
	isGlobal := false
]

{ #category : 'accessing' }
XSDeclaration >> isGlobal [

	^ isGlobal
]

{ #category : 'accessing' }
XSDeclaration >> isGlobal: anObject [

	isGlobal := anObject
]

{ #category : 'accessing' }
XSDeclaration >> label [

	^ name localName
]

{ #category : 'accessing' }
XSDeclaration >> name [

	^ name
]

{ #category : 'accessing' }
XSDeclaration >> name: anObject [

	name := anObject
]

{ #category : 'printing' }
XSDeclaration >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: name;
		nextPut: $)
]

{ #category : 'accessing' }
XSDeclaration >> type [

	^ type
]

{ #category : 'accessing' }
XSDeclaration >> type: anObject [

	type := anObject
]
