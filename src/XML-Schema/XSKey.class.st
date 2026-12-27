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

{ #category : 'accessing' }
XSKey >> elementName [
	"The name of the element that defines me in a schema document."

	^ 'key'
]

{ #category : 'testing' }
XSKey >> isKey [

	^ true
]
