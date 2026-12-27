"
I am a slash between two steps of a path. I evaluate the right one for every node on the left, and answer each node once, in the order of the document.
"
Class {
	#name : 'XSPathNode',
	#superclass : 'XSOperatorNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSPathNode >> evaluateIn: aFocus [

	| nodes results |
	nodes := left itemsIn: aFocus.
	(nodes allSatisfy: [ :each | each isNode ]) ifFalse: [
		XSExpressionError signal: 'XPTY0019' because: 'A step of a path needs a node before it' ].
	results := OrderedCollection new.
	nodes doWithIndex: [ :each :index | results addAll: (right itemsIn: (aFocus at: each position: index size: nodes size)) ].
	aFocus charge: results size.
	(results noneSatisfy: [ :each | each isNode ]) ifTrue: [ ^ results asArray ].
	(results allSatisfy: [ :each | each isNode ]) ifFalse: [
		XSExpressionError signal: 'XPTY0018' because: 'The last step of a path gives both nodes and values' ].
	^ XSSetNode ordered: results
]

{ #category : 'testing' }
XSPathNode >> needsContent [

	^ left needsContentToStart or: [ right needsContent ]
]

{ #category : 'testing' }
XSPathNode >> needsContentToStart [

	^ left needsContentToStart or: [ right needsContentToStart ]
]
