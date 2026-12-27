"
I am a number or a string in an expression, such as 12 or 'a'.
"
Class {
	#name : 'XSLiteralNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'value'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSLiteralNode class >> value: aSimpleValue [

	^ self new setValue: aSimpleValue
]

{ #category : 'evaluating' }
XSLiteralNode >> evaluateIn: aFocus [

	^ { value }
]

{ #category : 'testing' }
XSLiteralNode >> isInAlternativeProfile [

	^ true
]

{ #category : 'testing' }
XSLiteralNode >> isSimpleOperand [

	^ true
]

{ #category : 'testing' }
XSLiteralNode >> isStringLiteral [

	^ value primitiveName = 'string'
]

{ #category : 'private' }
XSLiteralNode >> setValue: aSimpleValue [

	value := aSimpleValue
]

{ #category : 'evaluating' }
XSLiteralNode >> value [

	^ value
]
