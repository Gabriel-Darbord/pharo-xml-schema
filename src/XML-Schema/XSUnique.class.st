"
I am the constraint xs:unique: no two key sequences are equal. An element with a missing field does not count.
"
Class {
	#name : 'XSUnique',
	#superclass : 'XSIdentityConstraint',
	#category : 'XML-Schema-Identity',
	#package : 'XML-Schema',
	#tag : 'Identity'
}

{ #category : 'accessing' }
XSUnique >> elementName [
	"The name of the element that defines me in a schema document."

	^ 'unique'
]
