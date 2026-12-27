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
