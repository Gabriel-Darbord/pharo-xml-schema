"
I accept the nodes of a kind, such as element() or text(), or all nodes: node(). I can also ask for a name and for a type: element(a, xs:date).
"
Class {
	#name : 'XSNodeTest',
	#superclass : 'XSItemTest',
	#instVars : [
		'kind',
		'nameTest',
		'type',
		'allowsNil',
		'isNameTest'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSNodeTest class >> any [
	"Answer the test for every node."

	^ self kind: nil name: nil
]

{ #category : 'instance creation' }
XSNodeTest class >> kind: aString name: aNameTest [
	"The kind is element, attribute, text or another one that no node here has. The test for the name can be nil."

	^ self new setKind: aString name: aNameTest
]

{ #category : 'testing' }
XSNodeTest >> accepts: anItem [

	anItem isNode ifFalse: [ ^ false ].
	(kind isNil or: [ kind = anItem kind ]) ifFalse: [ ^ false ].
	(nameTest isNil or: [ nameTest matches: anItem name ]) ifFalse: [ ^ false ].
	anItem checkExistence.
	type ifNil: [ ^ true ].
	^ (anItem isNilled not or: [ allowsNil ]) and: [ type value: anItem ]
]

{ #category : 'private' }
XSNodeTest >> beNameTest [

	isNameTest := true
]

{ #category : 'testing' }
XSNodeTest >> isAttributeTestBeyond: aCollection [
	"Answer whether I can accept an attribute that is not in aCollection. I cannot when I ask for one name and the attribute is there."

	(kind isNil or: [ kind = 'attribute' ]) ifFalse: [ ^ false ].
	(nameTest isNil or: [ nameTest isOneName not ]) ifTrue: [ ^ true ].
	^ aCollection noneSatisfy: [ :each | nameTest matches: each name ]
]

{ #category : 'testing' }
XSNodeTest >> isNameTest [
	"Answer whether I ask for nothing but a name, as @a does and not attribute(a)."

	^ isNameTest ifNil: [ false ]
]

{ #category : 'accessing' }
XSNodeTest >> kind [

	^ kind
]

{ #category : 'private' }
XSNodeTest >> setKind: aString name: aNameTest [

	kind := aString.
	nameTest := aNameTest.
	allowsNil := false
]

{ #category : 'accessing' }
XSNodeTest >> type: aBlock allowsNil: aBoolean [
	"aBlock answers whether the type of a node fits."

	type := aBlock.
	allowsNil := aBoolean
]
