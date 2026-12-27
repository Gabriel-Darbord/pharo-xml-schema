"
I am an element in the tree that an assertion sees. My content is ""simple"" when I hold a value, ""empty"", ""element-only"", or ""mixed"" when my text has no type.
"
Class {
	#name : 'XSDataElement',
	#superclass : 'XSDataNode',
	#instVars : [
		'attributes',
		'children',
		'content',
		'value',
		'isNilled',
		'context'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
XSDataElement >> addChild: aNode [

	children add: aNode.
	aNode parent: self
]

{ #category : 'accessing' }
XSDataElement >> attributes [

	^ attributes
]

{ #category : 'accessing' }
XSDataElement >> attributes: aCollection [

	attributes := aCollection.
	aCollection do: [ :each | each parent: self ]
]

{ #category : 'axes' }
XSDataElement >> attributesDo: aBlock [

	attributes do: aBlock
]

{ #category : 'accessing' }
XSDataElement >> beNilled [

	isNilled := true
]

{ #category : 'evaluating' }
XSDataElement >> checkAttributesFor: aNodeTest [
	"My type can have default attributes that the document does not show. Without the type nobody knows them."

	(isUnchecked and: [ aNodeTest isAttributeTestBeyond: attributes ]) ifTrue: [ self checkPart: 'attributes' ]
]

{ #category : 'accessing' }
XSDataElement >> children [

	^ children
]

{ #category : 'axes' }
XSDataElement >> childrenAfter: aNode do: aBlock [

	(self indexOf: aNode) + 1 to: children size do: [ :index | aBlock value: (children at: index) ]
]

{ #category : 'axes' }
XSDataElement >> childrenBefore: aNode do: aBlock [

	(self indexOf: aNode) - 1 to: 1 by: -1 do: [ :index | aBlock value: (children at: index) ]
]

{ #category : 'axes' }
XSDataElement >> childrenDo: aBlock [

	children do: aBlock
]

{ #category : 'accessing' }
XSDataElement >> content: aString [

	content := aString
]

{ #category : 'accessing' }
XSDataElement >> context [
	"The namespaces at my place in the document."

	^ context
]

{ #category : 'accessing' }
XSDataElement >> context: aContext [

	context := aContext
]

{ #category : 'axes' }
XSDataElement >> indexOf: aNode [
	"The children are in the order of the document."

	^ children findBinaryIndex: [ :each | aNode order - each order ]
]

{ #category : 'initialization' }
XSDataElement >> initialize [

	super initialize.
	attributes := #(  ).
	children := OrderedCollection new.
	content := 'mixed'.
	isNilled := false
]

{ #category : 'testing' }
XSDataElement >> isNilled [

	self checkPart: 'type'.
	^ isNilled
]

{ #category : 'accessing' }
XSDataElement >> kind [

	^ 'element'
]

{ #category : 'accessing' }
XSDataElement >> prefix [

	^ self prefixOf: name namespace allowsEmpty: true
]

{ #category : 'accessing' }
XSDataElement >> prefixOf: aNamespace allowsEmpty: aBoolean [

	aNamespace ifEmpty: [ ^ '' ].
	aNamespace = XSName xmlNamespace ifTrue: [ ^ 'xml' ].
	(aBoolean and: [ (context namespaceForPrefix: '') = aNamespace ]) ifTrue: [ ^ '' ].
	^ context namespaces associations
		  detect: [ :each | each value = aNamespace and: [ each key isNotEmpty ] ]
		  ifFound: [ :each | each key ]
		  ifNone: [ '' ]
]

{ #category : 'axes' }
XSDataElement >> reverseDescendantsDo: aBlock [

	children reverseDo: [ :each | each reverseDescendantsDo: aBlock ].
	aBlock value: self
]

{ #category : 'accessing' }
XSDataElement >> string [
	"All the text inside of me."

	value ifNotNil: [ children ifEmpty: [ ^ value string ] ].
	^ String streamContents: [ :stream |
		  self descendantsDo: [ :each | each kind = 'text' ifTrue: [ stream nextPutAll: each string ] ] ]
]

{ #category : 'accessing' }
XSDataElement >> typedAtoms [

	isNilled ifTrue: [ ^ #(  ) ].
	self checkKnown.
	content = 'simple' ifTrue: [ ^ value ifNil: [ { (XSSimpleValue untyped: self string) } ] ifNotNil: [ value atoms ] ].
	content = 'empty' ifTrue: [ ^ #(  ) ].
	content = 'element-only' ifTrue: [
		XSExpressionError signal: 'FOTY0012' because: ('The element {1} holds elements and no value' format: { name }) ].
	^ { (XSSimpleValue untyped: self string) }
]

{ #category : 'accessing' }
XSDataElement >> value: aSimpleValue [
	"The value of an element with simple content."

	value := aSimpleValue.
	content := 'simple'
]
