"
I am the constraint xs:keyref: each key sequence has to be one of the key or unique constraint that I refer to. Only the keys below the element with my own constraint count.
"
Class {
	#name : 'XSKeyref',
	#superclass : 'XSIdentityConstraint',
	#instVars : [
		'refer'
	],
	#category : 'XML-Schema-Identity',
	#package : 'XML-Schema',
	#tag : 'Identity'
}

{ #category : 'accessing' }
XSKeyref >> elementName [
	"The name of the element that defines me in a schema document."

	^ 'keyref'
]

{ #category : 'testing' }
XSKeyref >> isKeyref [

	^ true
]

{ #category : 'accessing' }
XSKeyref >> refer [

	^ refer
]

{ #category : 'accessing' }
XSKeyref >> refer: anObject [

	refer := anObject
]
