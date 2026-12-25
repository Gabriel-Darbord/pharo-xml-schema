"
I am the constraint xs:key: no two key sequences are equal, and no field is missing.
"
Class {
	#name : 'XSKey',
	#superclass : 'XSUnique',
	#category : 'XML-Schema-Identity',
	#package : 'XML-Schema',
	#tag : 'Identity'
}

{ #category : 'testing' }
XSKey >> isKey [

	^ true
]
