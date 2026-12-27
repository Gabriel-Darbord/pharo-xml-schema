"
I pass a sequence on when it is of a type, and signal an error when it is not: $value treat as xs:date.
"
Class {
	#name : 'XSTreatNode',
	#superclass : 'XSTypeTestNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSTreatNode >> evaluateIn: aFocus [

	| items |
	items := operand itemsIn: aFocus.
	(sequenceType matches: items) ifFalse: [
		XSExpressionError signal: 'XPDY0050' because: 'The value is not of the type after "treat as"' ].
	^ items
]
