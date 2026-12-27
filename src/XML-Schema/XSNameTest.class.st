"
I am a step of a path: a name, or a pattern for names. A namespace of nil allows every namespace, and a local name of nil allows every name.
"
Class {
	#name : 'XSNameTest',
	#superclass : 'Object',
	#instVars : [
		'namespace',
		'localName'
	],
	#category : 'XML-Schema-Identity',
	#package : 'XML-Schema',
	#tag : 'Identity'
}

{ #category : 'instance creation' }
XSNameTest class >> elementFrom: aString in: aContext rule: aRule [
	"Read the name test of an element. A name without a prefix is in the default namespace of the expression."

	| test |
	test := self from: aString in: aContext rule: aRule.
	^ (aString includes: $:) | test localName isNil
		  ifTrue: [ test ]
		  ifFalse: [ self namespace: aContext elementNamespace localName: test localName ]
]

{ #category : 'instance creation' }
XSNameTest class >> from: aString in: aContext rule: aRule [
	"Read a name test such as *, p:* or p:name. A name without a prefix is in no namespace."

	| index prefix namespace local |
	aString = '*' ifTrue: [ ^ self namespace: nil localName: nil ].
	index := aString indexOf: $:.
	local := aString allButFirst: index.
	namespace := ''.
	index > 0 ifTrue: [
			prefix := aString first: index - 1.
			namespace := (aContext namespaceForPrefix: prefix) ifNil: [
				             XSInvalidValue signalRule: aRule because: ('The prefix {1} in the path has no namespace' format: { prefix }) ] ].
	^ self namespace: namespace localName: (local = '*' ifFalse: [ local ])
]

{ #category : 'instance creation' }
XSNameTest class >> namespace: aString localName: anotherString [

	^ self new setNamespace: aString localName: anotherString
]

{ #category : 'testing' }
XSNameTest >> isOneName [
	"Answer whether only one name matches me."

	^ namespace isNotNil and: [ localName isNotNil ]
]

{ #category : 'accessing' }
XSNameTest >> localName [

	^ localName
]

{ #category : 'testing' }
XSNameTest >> matches: anXSName [

	^ (namespace isNil or: [ namespace = anXSName namespace ]) and: [ localName isNil or: [ localName = anXSName localName ] ]
]

{ #category : 'accessing' }
XSNameTest >> namespace [

	^ namespace
]

{ #category : 'initialization' }
XSNameTest >> setNamespace: aString localName: anotherString [

	namespace := aString.
	localName := anotherString
]
