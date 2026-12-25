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
XSReport >> isValid [

	^ problems isEmpty
]

{ #category : 'printing' }
XSReport >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	problems ifEmpty: [ aStream nextPutAll: 'valid' ] ifNotEmpty: [
			aStream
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
