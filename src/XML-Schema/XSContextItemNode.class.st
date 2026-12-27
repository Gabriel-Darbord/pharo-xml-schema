"
I am the dot in an expression, which stands for the current item.
"
Class {
	#name : 'XSContextItemNode',
	#superclass : 'XSExpressionNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSContextItemNode >> evaluateIn: aFocus [

	^ { aFocus item }
]

{ #category : 'testing' }
XSContextItemNode >> isContextItem [

	^ true
]

{ #category : 'testing' }
XSContextItemNode >> needsContent [

	^ true
]

{ #category : 'testing' }
XSContextItemNode >> needsContentToStart [
	"The dot before a slash only names the element."

	^ false
]
