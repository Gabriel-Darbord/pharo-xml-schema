"
An expression is correct, but this library does not support a part of it. Then nobody knows its result, so it counts neither as true nor as false.
"
Class {
	#name : 'XSUnsupportedExpression',
	#superclass : 'XSExpressionProblem',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'signaling' }
XSUnsupportedExpression class >> signalFor: aString [

	^ self new signal: ('This library does not support {1}' format: { aString })
]

{ #category : 'accessing' }
XSUnsupportedExpression >> openRule [

	^ XSProblem unsupportedRule
]
