"
I am the reason why an expression has no result. My code is that of the standard for XPath, such as FOAR0001 for a division by zero.

My subclasses tell whether somebody can be blamed: XSInvalidExpression for a wrong expression, XSExpressionError for an error with the values of a document, XSUnsupportedExpression and XSLimitReached for what this library cannot do.
"
Class {
	#name : 'XSExpressionProblem',
	#superclass : 'XSError',
	#instVars : [
		'code'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'signaling' }
XSExpressionProblem class >> signal: aCode because: aReason [

	^ self new
		  code: aCode;
		  signal: aReason
]

{ #category : 'accessing' }
XSExpressionProblem >> code [

	^ code
]

{ #category : 'accessing' }
XSExpressionProblem >> code: aString [

	code := aString
]

{ #category : 'accessing' }
XSExpressionProblem >> openRule [
	"The rule of a problem that leaves open whether something is valid, or nil when I tell about a mistake."

	^ nil
]

{ #category : 'accessing' }
XSExpressionProblem >> sentence [
	"What happened, with the code of the standard."

	^ code ifNil: [ self messageText ] ifNotNil: [
			  '{1} ({2})' format: {
					  self messageText.
					  code } ]
]
