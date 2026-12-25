"
I am a constraint on the values below an element. My selector finds elements, and my fields give the values of each of them, its key sequence. My subclasses say what has to hold for these sequences.
"
Class {
	#name : 'XSIdentityConstraint',
	#superclass : 'Object',
	#instVars : [
		'name',
		'selector',
		'fields'
	],
	#category : 'XML-Schema-Identity',
	#package : 'XML-Schema',
	#tag : 'Identity'
}

{ #category : 'accessing' }
XSIdentityConstraint >> fields [

	^ fields
]

{ #category : 'accessing' }
XSIdentityConstraint >> fields: anObject [

	fields := anObject
]

{ #category : 'testing' }
XSIdentityConstraint >> isKey [
	"Answer whether every field needs a value."

	^ false
]

{ #category : 'testing' }
XSIdentityConstraint >> isKeyref [

	^ false
]

{ #category : 'accessing' }
XSIdentityConstraint >> name [

	^ name
]

{ #category : 'accessing' }
XSIdentityConstraint >> name: anObject [

	name := anObject
]

{ #category : 'printing' }
XSIdentityConstraint >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: name;
		nextPut: $)
]

{ #category : 'accessing' }
XSIdentityConstraint >> selector [

	^ selector
]

{ #category : 'accessing' }
XSIdentityConstraint >> selector: anObject [

	selector := anObject
]
