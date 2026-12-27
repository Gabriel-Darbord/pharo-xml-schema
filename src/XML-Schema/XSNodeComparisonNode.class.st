"
I compare the place of two nodes: ""is"" asks whether they are the same, << and >> which one comes first.
"
Class {
	#name : 'XSNodeComparisonNode',
	#superclass : 'XSOperatorNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSNodeComparisonNode >> evaluateIn: aFocus [

	| first second |
	first := self nodeOf: left in: aFocus.
	second := self nodeOf: right in: aFocus.
	(first isNil or: [ second isNil ]) ifTrue: [ ^ #(  ) ].
	^ { (XSSimpleValue boolean: (operator = 'is'
			    ifTrue: [ first == second ]
			    ifFalse: [
					    operator = '<<'
						    ifTrue: [ first order < second order ]
						    ifFalse: [ first order > second order ] ])) }
]

{ #category : 'evaluating' }
XSNodeComparisonNode >> nodeOf: aPart in: aFocus [

	| nodes |
	nodes := aPart nodesIn: aFocus.
	nodes size > 1 ifTrue: [ XSExpressionError signal: 'XPTY0004' because: 'The operator needs one node and not several ones' ].
	^ nodes ifEmpty: [ nil ] ifNotEmpty: [ nodes first ]
]
