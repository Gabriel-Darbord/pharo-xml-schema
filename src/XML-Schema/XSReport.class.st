"
I am the result of a validation. My problems are all errors of the document, each one as an XSProblem with its place, its rule and its reason.

	(schema validate: '<order/>') isValid
"
Class {
	#name : 'XSReport',
	#superclass : 'Object',
	#instVars : [
		'uri',
		'problems',
		'source'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'testing' }
XSReport >> isUndecided [
	"Answer whether nobody knows if the document is valid: a limit was reached or something is not supported, and there is no error. Then isValid answers false too."

	^ problems isNotEmpty and: [ problems allSatisfy: [ :each | each isOpen ] ]
]

{ #category : 'testing' }
XSReport >> isValid [

	^ problems isEmpty
]

{ #category : 'testing' }
XSReport >> outcome [
	"Answer 'valid', 'invalid' or 'undecided'."

	self isValid ifTrue: [ ^ 'valid' ].
	^ self isUndecided
		  ifTrue: [ 'undecided' ]
		  ifFalse: [ 'invalid' ]
]

{ #category : 'printing' }
XSReport >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self outcome.
	problems ifNotEmpty: [
			aStream
				nextPutAll: ', ';
				print: problems size;
				nextPutAll: (' problem' asPluralBasedOn: problems size) ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
XSReport >> problems [

	^ problems
]

{ #category : 'accessing' }
XSReport >> problems: aCollection [

	problems := aCollection asArray
]

{ #category : 'accessing' }
XSReport >> source [
	"The document: a string, bytes or a file. It is nil for a tree, and for a stream, which can be read only once."

	^ source
]

{ #category : 'accessing' }
XSReport >> source: anObject [

	source := anObject
]

{ #category : 'accessing' }
XSReport >> uri [

	^ uri
]

{ #category : 'accessing' }
XSReport >> uri: anObject [

	uri := anObject
]
