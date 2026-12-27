"
I am the type double of XML Schema 1.1, which also knows the literal +INF.
"
Class {
	#name : 'XSDoublePrimitive11',
	#superclass : 'XSDoublePrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'reading' }
XSDoublePrimitive11 >> valueFrom: aString in: aContext [

	^ super
		  valueFrom: (aString = '+INF'
				   ifTrue: [ 'INF' ]
				   ifFalse: [ aString ])
		  in: aContext
]
