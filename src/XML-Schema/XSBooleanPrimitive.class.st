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

	^ #( 'pattern' 'whiteSpace' )
]

{ #category : 'reading' }
XSBooleanPrimitive >> valueFrom: aString in: aContext [

	(aString = 'true' or: [ aString = '1' ]) ifTrue: [ ^ true ].
	(aString = 'false' or: [ aString = '0' ]) ifTrue: [ ^ false ].
	^ nil
]
