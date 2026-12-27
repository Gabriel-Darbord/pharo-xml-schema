"
I am the type boolean, with the values true and false.
"
Class {
	#name : 'XSBooleanPrimitive',
	#superclass : 'XSPrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'accessing' }
XSBooleanPrimitive >> facetNames [

	^ #( 'pattern' 'whiteSpace' 'assertion' )
]

{ #category : 'expressions' }
XSBooleanPrimitive >> hasOrder [
	^ true
]

{ #category : 'expressions' }
XSBooleanPrimitive >> hasTruth [
	^ true
]

{ #category : 'expressions' }
XSBooleanPrimitive >> isTrue: aValue [

	^ aValue
]

{ #category : 'expressions' }
XSBooleanPrimitive >> orderOf: aValue with: anotherValue [

	aValue = anotherValue ifTrue: [ ^ 0 ].
	^ aValue
		  ifTrue: [ 1 ]
		  ifFalse: [ -1 ]
]

{ #category : 'expressions' }
XSBooleanPrimitive >> stringOf: aValue [

	^ aValue printString
]

{ #category : 'reading' }
XSBooleanPrimitive >> valueFrom: aString in: aContext [

	(aString = 'true' or: [ aString = '1' ]) ifTrue: [ ^ true ].
	(aString = 'false' or: [ aString = '0' ]) ifTrue: [ ^ false ].
	^ nil
]
