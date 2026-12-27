"
I combine two sets of nodes: union, intersect or except. My result is in the order of the document.
"
Class {
	#name : 'XSSetNode',
	#superclass : 'XSOperatorNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'ordering' }
XSSetNode class >> ordered: aCollection [
	"Answer the nodes of aCollection once, in the order of the document."

	^ aCollection asIdentitySet asArray sort: [ :first :second | first order <= second order ]
]

{ #category : 'evaluating' }
XSSetNode >> evaluateIn: aFocus [

	| first second |
	first := left nodesIn: aFocus.
	second := (right nodesIn: aFocus) asIdentitySet.
	aFocus charge: first size + second size.
	operator = 'union' ifTrue: [
			^ self class ordered: (second
					   addAll: first;
					   yourself) ].
	operator = 'intersect' ifTrue: [ ^ self class ordered: (first select: [ :each | second includes: each ]) ].
	^ self class ordered: (first reject: [ :each | second includes: each ])
]
