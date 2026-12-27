"
I am a variable in an expression, such as $value.
"
Class {
	#name : 'XSVariableNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'name'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSVariableNode class >> name: aString [

	^ self new setName: aString
]

{ #category : 'evaluating' }
XSVariableNode >> evaluateIn: aFocus [

	^ aFocus valueOf: name
]

{ #category : 'private' }
XSVariableNode >> setName: aString [

	name := aString
]
