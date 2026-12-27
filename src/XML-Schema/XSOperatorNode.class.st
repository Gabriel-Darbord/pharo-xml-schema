"
I am an operator between two parts of an expression.
"
Class {
	#name : 'XSOperatorNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'left',
		'right',
		'operator'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSOperatorNode class >> left: aNode operator: aString right: anotherNode [

	^ self new setLeft: aNode operator: aString right: anotherNode
]

{ #category : 'accessing' }
XSOperatorNode >> parts [

	^ {
		  left.
		  right }
]

{ #category : 'private' }
XSOperatorNode >> setLeft: aNode operator: aString right: anotherNode [

	left := aNode.
	operator := aString.
	right := anotherNode
]
