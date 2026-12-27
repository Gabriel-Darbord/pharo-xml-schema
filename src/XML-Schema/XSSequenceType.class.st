"
I am the type of a sequence in an expression: a test for each item, and how many items there can be. Without a test I am the type of the empty sequence.
"
Class {
	#name : 'XSSequenceType',
	#superclass : 'Object',
	#instVars : [
		'test',
		'minimum',
		'isRepeated'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSSequenceType class >> empty [

	^ self new setTest: nil minimum: 0 repeated: false
]

{ #category : 'instance creation' }
XSSequenceType class >> test: aTest occurrence: aCharacter [
	"The character is one of ? * + or nil for exactly one item."

	^ self new
		  setTest: aTest
		  minimum: (aCharacter = $? | (aCharacter = $*)
				   ifTrue: [ 0 ]
				   ifFalse: [ 1 ])
		  repeated: aCharacter = $* | (aCharacter = $+)
]

{ #category : 'testing' }
XSSequenceType >> matches: aCollection [

	aCollection size < minimum ifTrue: [ ^ false ].
	aCollection ifEmpty: [ ^ true ].
	test ifNil: [ ^ false ].
	(aCollection size > 1 and: [ isRepeated not ]) ifTrue: [ ^ false ].
	^ aCollection allSatisfy: [ :each | test accepts: each ]
]

{ #category : 'private' }
XSSequenceType >> setTest: aTest minimum: anInteger repeated: aBoolean [

	test := aTest.
	minimum := anInteger.
	isRepeated := aBoolean
]
