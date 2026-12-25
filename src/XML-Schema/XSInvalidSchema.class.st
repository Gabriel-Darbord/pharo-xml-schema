"
I am signalled when a schema breaks rules of the standard. My problems tell all of them, see XSProblem.

	[ XSSchema fromString: aString ] on: XSInvalidSchema do: [ :error | error problems ]
"
Class {
	#name : 'XSInvalidSchema',
	#superclass : 'XSError',
	#instVars : [
		'problems'
	],
	#category : 'XML-Schema-Errors',
	#package : 'XML-Schema',
	#tag : 'Errors'
}

{ #category : 'signalling' }
XSInvalidSchema class >> signalProblems: aCollection [

	^ self new
		  setProblems: aCollection;
		  signal
]

{ #category : 'accessing' }
XSInvalidSchema >> problems [

	^ problems
]

{ #category : 'initialization' }
XSInvalidSchema >> setProblems: aCollection [

	problems := aCollection.
	self messageText: (String streamContents: [ :stream |
				 stream
					 nextPutAll: 'The schema is not valid. ';
					 print: problems first.
				 problems size > 1 ifTrue: [
						 stream
							 nextPutAll: ' (';
							 print: problems size - 1;
							 nextPutAll: ' more)' ] ])
]
