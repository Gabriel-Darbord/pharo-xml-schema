"
I am the default value or the fixed value of an element or an attribute.

My value is a typed value, see XSSimpleValue. It is nil for an element with mixed content, where only the string counts.
"
Class {
	#name : 'XSValueConstraint',
	#superclass : 'Object',
	#instVars : [
		'lexical',
		'value',
		'isFixed'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'comparing' }
XSValueConstraint >> hasSameValueAs: aConstraint [
	"Answer whether both of us have the same value. Without a value the strings count."

	^ value isNil | aConstraint value isNil
		  ifTrue: [ lexical = aConstraint lexical ]
		  ifFalse: [ value = aConstraint value ]
]

{ #category : 'accessing' }
XSValueConstraint >> isFixed [

	^ isFixed
]

{ #category : 'accessing' }
XSValueConstraint >> isFixed: anObject [

	isFixed := anObject
]

{ #category : 'accessing' }
XSValueConstraint >> lexical [

	^ lexical
]

{ #category : 'accessing' }
XSValueConstraint >> lexical: anObject [

	lexical := anObject
]

{ #category : 'printing' }
XSValueConstraint >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< (isFixed
				 ifTrue: [ '(fixed ' ]
				 ifFalse: [ '(default ' ]);
		print: lexical;
		nextPut: $)
]

{ #category : 'evaluating' }
XSValueConstraint >> value [

	^ value
]

{ #category : 'accessing' }
XSValueConstraint >> value: anObject [

	value := anObject
]
