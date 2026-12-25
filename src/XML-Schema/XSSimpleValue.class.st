"
I am a value of a simple type, together with the type that gave it. For a union this is the member type that accepted the literal.

	| typed |
	typed := XSBuiltInTypes decimal typedValueFrom: '12.50'.
	typed value. ""12.50s2""
	typed type name localName. ""decimal""

Two of me are equal when the values are equal in the sense of the standard. Values of different primitive types are never equal: the string 1 is not the number 1.
"
Class {
	#name : 'XSSimpleValue',
	#superclass : 'Object',
	#instVars : [
		'type',
		'value',
		'lexical'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'instance creation' }
XSSimpleValue class >> type: aSimpleType value: anObject lexical: aString [

	^ self new setType: aSimpleType value: anObject lexical: aString
]

{ #category : 'comparing' }
XSSimpleValue >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ type primitive == anObject type primitive and: [ self key = anObject key ] ]
]

{ #category : 'enumerating' }
XSSimpleValue >> atomsDo: aBlock [
	"Evaluate aBlock with each value that cannot be divided."

	aBlock value: self
]

{ #category : 'comparing' }
XSSimpleValue >> compare: aSimpleValue [
	"Answer -1, 0 or 1, or nil when no order is defined."

	type primitive == aSimpleValue type primitive ifFalse: [ ^ nil ].
	^ type primitive compare: value with: aSimpleValue value
]

{ #category : 'comparing' }
XSSimpleValue >> hash [

	^ self key hash
]

{ #category : 'accessing' }
XSSimpleValue >> key [

	^ type primitive keyFor: value
]

{ #category : 'accessing' }
XSSimpleValue >> lexical [
	"The literal, with its white space normalized."

	^ lexical
]

{ #category : 'printing' }
XSSimpleValue >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: value;
		nextPut: $)
]

{ #category : 'initialization' }
XSSimpleValue >> setType: aSimpleType value: anObject lexical: aString [

	type := aSimpleType.
	value := anObject.
	lexical := aString
]

{ #category : 'accessing' }
XSSimpleValue >> size [
	"The length for the facets length, minLength and maxLength, or nil when every length is right."

	^ type primitive sizeOf: value
]

{ #category : 'accessing' }
XSSimpleValue >> type [
	"The type that read the value. For a union it is the member type that accepted the literal."

	^ type
]

{ #category : 'evaluating' }
XSSimpleValue >> value [

	^ value
]
