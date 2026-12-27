"
I am the type float of XML Schema 1.1, which also knows the literal +INF.
"
Class {
	#name : 'XSFloatPrimitive11',
	#superclass : 'XSFloatPrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'reading' }
XSFloatPrimitive11 >> valueFrom: aString in: aContext [

	^ super
		  valueFrom: (aString = '+INF'
				   ifTrue: [ 'INF' ]
				   ifFalse: [ aString ])
		  in: aContext
]
