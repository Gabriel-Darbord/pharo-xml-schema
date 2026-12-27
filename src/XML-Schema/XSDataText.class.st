"
I am the text between two tags in the tree that an assertion sees.
"
Class {
	#name : 'XSDataText',
	#superclass : 'XSDataNode',
	#instVars : [
		'string'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSDataText >> checkExistence [
	"A text of nothing but spaces can go away, and an empty one can be a default value. That depends on the type of the element."

	(string allSatisfy: [ :each | each isSeparator ]) ifTrue: [ self checkKnown ]
]

{ #category : 'accessing' }
XSDataText >> kind [

	^ 'text'
]

{ #category : 'accessing' }
XSDataText >> string [

	self checkKnown.
	^ string
]

{ #category : 'accessing' }
XSDataText >> string: aString [

	string := aString
]

{ #category : 'accessing' }
XSDataText >> typedAtoms [

	^ { (XSSimpleValue untyped: self string) }
]
