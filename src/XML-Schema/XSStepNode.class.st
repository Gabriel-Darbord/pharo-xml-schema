"
I am a step of a path: from the current node I go along an axis, and I take the nodes that a test accepts, such as child::a or @b.
"
Class {
	#name : 'XSStepNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'axis',
		'test'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
XSStepNode class >> axes [
	"The axes of XPath, with the messages for a node."

	^ {
		  ('child' -> #childrenDo:).
		  ('descendant' -> #descendantsDo:).
		  ('attribute' -> #attributesDo:).
		  ('self' -> #selfDo:).
		  ('descendant-or-self' -> #selfAndDescendantsDo:).
		  ('following-sibling' -> #followingSiblingsDo:).
		  ('following' -> #followingDo:).
		  ('parent' -> #parentDo:).
		  ('ancestor' -> #ancestorsDo:).
		  ('preceding-sibling' -> #precedingSiblingsDo:).
		  ('preceding' -> #precedingDo:).
		  ('ancestor-or-self' -> #selfAndAncestorsDo:) } asDictionary
]

{ #category : 'instance creation' }
XSStepNode class >> axis: aString test: aNodeTest [

	^ self new setAxis: aString test: aNodeTest
]

{ #category : 'evaluating' }
XSStepNode >> evaluateIn: aFocus [
	"A reverse axis gives the nearest node first, which the numbers in a predicate count from."

	| found |
	found := Array streamContents: [ :stream |
			         self nodeIn: aFocus perform: (self class axes at: axis) with: [ :each |
					         aFocus charge: 1.
					         (test accepts: each) ifTrue: [ stream nextPut: each ] ] ].
	axis = 'attribute' ifTrue: [ aFocus item checkAttributesFor: test ].
	^ found
]

{ #category : 'testing' }
XSStepNode >> isInAlternativeProfile [

	^ self isSimpleOperand
]

{ #category : 'testing' }
XSStepNode >> isSimpleOperand [

	^ axis = 'attribute' and: [ test kind = 'attribute' and: [ test isNameTest ] ]
]

{ #category : 'testing' }
XSStepNode >> needsContent [
	"The value of an element is its content. So self and parent need it like a dot does."

	^ axis ~= 'attribute'
]

{ #category : 'testing' }
XSStepNode >> needsContentToStart [

	^ (#( 'attribute' 'self' 'parent' ) includes: axis) not
]

{ #category : 'evaluating' }
XSStepNode >> nodeIn: aFocus perform: aSelector with: aBlock [

	| node |
	node := aFocus item.
	node isNode ifFalse: [ XSExpressionError signal: 'XPTY0020' because: 'A step of a path needs a node' ].
	node perform: aSelector with: aBlock
]

{ #category : 'private' }
XSStepNode >> setAxis: aString test: aNodeTest [

	axis := aString.
	test := aNodeTest
]
