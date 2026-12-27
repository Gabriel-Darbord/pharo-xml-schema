"
I am a part of an XPath expression. My subclasses are the kinds of parts, such as a comparison or a step of a path. The value of a part is always a sequence of items: nodes of a document and XSSimpleValue.

An XSExpressionParser makes the tree. An XSFocus gives what surrounds a part while it is evaluated.
"
Class {
	#name : 'XSExpressionNode',
	#superclass : 'Object',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSExpressionNode >> atomIn: aFocus [
	"Answer my only value, or nil when I have none."

	| atoms |
	atoms := self atomsIn: aFocus.
	atoms ifEmpty: [ ^ nil ].
	atoms size = 1 ifFalse: [ XSExpressionError signal: 'XPTY0004' because: 'An operator needs one value and not several ones' ].
	^ atoms first
]

{ #category : 'evaluating' }
XSExpressionNode >> atomsIn: aFocus [
	"Answer the values of my items, without the nodes that hold them."

	^ self atomsOf: (self itemsIn: aFocus) in: aFocus
]

{ #category : 'evaluating' }
XSExpressionNode >> atomsOf: aCollection in: aFocus [

	(aCollection noneSatisfy: [ :each | each isNode ]) ifTrue: [ ^ aCollection ].
	^ Array streamContents: [ :stream |
			  aCollection do: [ :each |
					  each isNode
						  ifFalse: [ stream nextPut: each ]
						  ifTrue: [
								  | atoms |
								  atoms := each typedAtoms.
								  aFocus charge: (atoms size = 1
										   ifTrue: [ 1 + (atoms first weight // 16) ]
										   ifFalse: [ atoms size + 1 ]).
								  stream nextPutAll: atoms ] ] ]
]

{ #category : 'evaluating' }
XSExpressionNode >> evaluateIn: aFocus [

	^ self subclassResponsibility
]

{ #category : 'testing' }
XSExpressionNode >> isCast [

	^ false
]

{ #category : 'testing' }
XSExpressionNode >> isContextItem [

	^ false
]

{ #category : 'testing' }
XSExpressionNode >> isInAlternativeProfile [
	"Answer whether the standard allows me in the condition of a type alternative. It lets an implementation refuse everything outside of a small part of XPath, and this library does so."

	^ false
]

{ #category : 'testing' }
XSExpressionNode >> isSimpleOperand [
	"Answer whether I am an attribute or a literal. See isInAlternativeProfile."

	^ false
]

{ #category : 'testing' }
XSExpressionNode >> isStringLiteral [

	^ false
]

{ #category : 'evaluating' }
XSExpressionNode >> isTrueIn: aFocus [
	"Answer my value as a condition: a sequence that begins with a node is true, and one value alone has its own truth."

	| items |
	items := self itemsIn: aFocus.
	items ifEmpty: [ ^ false ].
	items first isNode ifTrue: [ ^ true ].
	items size = 1 ifTrue: [ ^ items first isTrue ].
	^ XSExpressionError signal: 'FORG0006' because: 'A sequence of several values is no condition'
]

{ #category : 'evaluating' }
XSExpressionNode >> itemsIn: aFocus [
	"Answer my value, a sequence of items."

	aFocus charge: 1.
	^ self evaluateIn: aFocus
]

{ #category : 'testing' }
XSExpressionNode >> needsContent [
	"Answer whether my value may depend on what is inside of the element, and not only on its attributes and its own value. When it does, the validator has to keep the content."

	^ self parts anySatisfy: [ :each | each needsContent ]
]

{ #category : 'testing' }
XSExpressionNode >> needsContentToStart [
	"Answer the same as needsContent when I am the begin of a path. Then only the nodes that I find count, and not what is in them."

	^ self needsContent
]

{ #category : 'evaluating' }
XSExpressionNode >> nodesIn: aFocus [

	| items |
	items := self itemsIn: aFocus.
	(items allSatisfy: [ :each | each isNode ]) ifFalse: [
		XSExpressionError signal: 'XPTY0004' because: 'An operator needs nodes and not values' ].
	^ items
]

{ #category : 'accessing' }
XSExpressionNode >> parts [
	"The parts of the expression that I consist of."

	^ #(  )
]
