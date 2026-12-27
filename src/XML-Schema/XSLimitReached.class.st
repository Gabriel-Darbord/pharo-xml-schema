"
An expression needed more work or was nested deeper than this library allows. Then nobody knows its result, so it counts neither as true nor as false.
"
Class {
	#name : 'XSLimitReached',
	#superclass : 'XSExpressionProblem',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'signaling' }
XSLimitReached class >> signalFor: aString [

	^ self new signal: aString
]

{ #category : 'accessing' }
XSLimitReached >> openRule [

	^ XSProblem limitRule
]
