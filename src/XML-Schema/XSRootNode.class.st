"
I am the slash at the begin of a path, which stands for a whole document. An assertion sees only an element and what is inside, and never the document. So I always give an error, as the standard says.
"
Class {
	#name : 'XSRootNode',
	#superclass : 'XSExpressionNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSRootNode >> evaluateIn: aFocus [

	^ XSExpressionError signal: 'XPDY0050' because: 'The tree here begins with an element and not with a document'
]
