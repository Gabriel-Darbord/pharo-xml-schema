"
I accept every item of a sequence: item(). My subclasses accept only values of a type or nodes of a kind.
"
Class {
	#name : 'XSItemTest',
	#superclass : 'Object',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'testing' }
XSItemTest >> accepts: anItem [

	^ true
]
