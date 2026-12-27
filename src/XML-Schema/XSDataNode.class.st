"
I am a node of the tree that an assertion sees. The tree holds one element of a document and what is inside. It begins with the element that has the assertion, so nothing outside of it can be reached.

I have an open rule when nobody knows my value, see XSUnknownValue. When I am also unchecked, nobody knows my type. Then an expression can use my name and what the document holds, but not what depends on the type.
"
Class {
	#name : 'XSDataNode',
	#superclass : 'Object',
	#instVars : [
		'name',
		'parent',
		'order',
		'type',
		'openRule',
		'isUnchecked'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'axes' }
XSDataNode >> ancestorsDo: aBlock [

	parent ifNotNil: [ parent selfAndAncestorsDo: aBlock ]
]

{ #category : 'axes' }
XSDataNode >> attributesDo: aBlock [
	"Only elements have attributes."

	
]

{ #category : 'building' }
XSDataNode >> beUncheckedFor: aString [
	"A check came to no end before my type was known. aString is the rule of the problem that says so. The rest of me is then unknown too, but for my name and what the document holds."

	openRule := aString.
	isUnchecked := true
]

{ #category : 'evaluating' }
XSDataNode >> checkAttributesFor: aNodeTest [
	"Only elements have attributes."

	
]

{ #category : 'evaluating' }
XSDataNode >> checkExistence [
	"The document holds me, so I am there."

	
]

{ #category : 'evaluating' }
XSDataNode >> checkKnown [

	openRule ifNotNil: [ XSUnknownValue signalFor: self rule: openRule ]
]

{ #category : 'evaluating' }
XSDataNode >> checkPart: aString [
	"The expression asks for a part of me that only a check can tell, such as my type."

	isUnchecked ifTrue: [ XSUnknownValue signalFor: self part: aString rule: openRule ]
]

{ #category : 'axes' }
XSDataNode >> childrenDo: aBlock [
	"Only elements have children."

	
]

{ #category : 'axes' }
XSDataNode >> descendantsDo: aBlock [

	self childrenDo: [ :each | each selfAndDescendantsDo: aBlock ]
]

{ #category : 'axes' }
XSDataNode >> followingDo: aBlock [
	"The nodes that begin after I end."

	self followingSiblingsDo: [ :each | each selfAndDescendantsDo: aBlock ].
	parent ifNotNil: [ parent followingDo: aBlock ]
]

{ #category : 'axes' }
XSDataNode >> followingSiblingsDo: aBlock [

	parent ifNotNil: [ parent childrenAfter: self do: aBlock ]
]

{ #category : 'initialization' }
XSDataNode >> initialize [

	super initialize.
	isUnchecked := false
]

{ #category : 'testing' }
XSDataNode >> isNilled [

	^ false
]

{ #category : 'testing' }
XSDataNode >> isNode [

	^ true
]

{ #category : 'accessing' }
XSDataNode >> kind [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
XSDataNode >> name [

	^ name
]

{ #category : 'accessing' }
XSDataNode >> name: anXSName [

	name := anXSName
]

{ #category : 'accessing' }
XSDataNode >> openRule: aString [
	"The value of this node was checked, but the check came to no end. This is the rule of the problem that says so."

	openRule := aString
]

{ #category : 'accessing' }
XSDataNode >> order [
	"My place in the document. A node that comes later has a greater number."

	^ order
]

{ #category : 'accessing' }
XSDataNode >> order: anInteger [

	order := anInteger
]

{ #category : 'accessing' }
XSDataNode >> parent [

	^ parent
]

{ #category : 'accessing' }
XSDataNode >> parent: anElement [

	parent := anElement
]

{ #category : 'axes' }
XSDataNode >> parentDo: aBlock [

	parent ifNotNil: [ aBlock value: parent ]
]

{ #category : 'axes' }
XSDataNode >> precedingDo: aBlock [
	"The nodes that end before I begin, the nearest first."

	self precedingSiblingsDo: [ :each | each reverseDescendantsDo: aBlock ].
	parent ifNotNil: [ parent precedingDo: aBlock ]
]

{ #category : 'axes' }
XSDataNode >> precedingSiblingsDo: aBlock [

	parent ifNotNil: [ parent childrenBefore: self do: aBlock ]
]

{ #category : 'accessing' }
XSDataNode >> prefix [
	"The prefix of my name in the document. I look for one with my namespace, and an element prefers the empty one."

	^ nil
]

{ #category : 'axes' }
XSDataNode >> reverseDescendantsDo: aBlock [
	"My descendants and then myself, all of them backwards."

	aBlock value: self
]

{ #category : 'axes' }
XSDataNode >> selfAndAncestorsDo: aBlock [

	aBlock value: self.
	self ancestorsDo: aBlock
]

{ #category : 'axes' }
XSDataNode >> selfAndDescendantsDo: aBlock [

	aBlock value: self.
	self descendantsDo: aBlock
]

{ #category : 'axes' }
XSDataNode >> selfDo: aBlock [

	aBlock value: self
]

{ #category : 'accessing' }
XSDataNode >> string [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
XSDataNode >> type [
	"The type that validation gave me, or nil when nothing was validated."

	self checkPart: 'type'.
	^ type
]

{ #category : 'accessing' }
XSDataNode >> type: aType [

	type := aType
]

{ #category : 'accessing' }
XSDataNode >> typedAtoms [
	"Answer the values that I hold."

	^ self subclassResponsibility
]
