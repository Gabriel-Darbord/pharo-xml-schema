"
I keep the items of a sequence for which a condition holds: a[@b]. A number as the condition is a position: a[1].
"
Class {
	#name : 'XSFilterNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'operand',
		'predicate'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSFilterNode class >> on: aNode predicate: anotherNode [

	^ self new setOperand: aNode predicate: anotherNode
]

{ #category : 'evaluating' }
XSFilterNode >> acceptsIn: aFocus [

	| items |
	items := predicate itemsIn: aFocus.
	items ifEmpty: [ ^ false ].
	items first isNode ifTrue: [ ^ true ].
	items size = 1 ifFalse: [ XSExpressionError signal: 'FORG0006' because: 'A sequence of several values is no condition' ].
	^ items first isNumeric
		  ifTrue: [ items first value = aFocus position ]
		  ifFalse: [ items first isTrue ]
]

{ #category : 'evaluating' }
XSFilterNode >> evaluateIn: aFocus [

	| items |
	items := operand itemsIn: aFocus.
	aFocus charge: items size.
	^ Array streamContents: [ :stream |
			  items doWithIndex: [ :each :index |
				  (self acceptsIn: (aFocus at: each position: index size: items size)) ifTrue: [ stream nextPut: each ] ] ]
]

{ #category : 'testing' }
XSFilterNode >> needsContentToStart [

	^ operand needsContentToStart or: [ predicate needsContent ]
]

{ #category : 'accessing' }
XSFilterNode >> parts [

	^ {
		  operand.
		  predicate }
]

{ #category : 'private' }
XSFilterNode >> setOperand: aNode predicate: anotherNode [

	operand := aNode.
	predicate := anotherNode
]
