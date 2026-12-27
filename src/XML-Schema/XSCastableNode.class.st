"
I ask whether a value can be cast to a type: @a castable as xs:date.
"
Class {
	#name : 'XSCastableNode',
	#superclass : 'XSCastNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSCastableNode >> evaluateIn: aFocus [

	^ { (XSSimpleValue boolean: (self isTrueIn: aFocus)) }
]

{ #category : 'testing' }
XSCastableNode >> isInAlternativeProfile [

	^ false
]

{ #category : 'testing' }
XSCastableNode >> isSimpleOperand [

	^ false
]

{ #category : 'evaluating' }
XSCastableNode >> isTrueIn: aFocus [

	| atoms |
	atoms := operand atomsIn: aFocus.
	atoms ifEmpty: [ ^ isOptional ].
	atoms size = 1 ifFalse: [ ^ false ].
	^ [
		  self cast: atoms first.
		  true ]
		  on: XSExpressionError
		  do: [ false ]
]
