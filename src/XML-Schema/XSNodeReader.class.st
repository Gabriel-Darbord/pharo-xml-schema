"
I read a schema document into a tree of XSNode.

	XSNodeReader read: '<a><b/></a>'.
"
Class {
	#name : 'XSNodeReader',
	#superclass : 'XSContentHandler',
	#instVars : [
		'root',
		'current',
		'uri'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'reading' }
XSNodeReader class >> read: aSource [
	"Answer the root element of the document in aSource. Signal an error of XMLParser when it is not well-formed."

	^ (self reading: aSource) parseDocument root
]

{ #category : 'handling - content' }
XSNodeReader >> endElement: anXSName [

	current := current parent
]

{ #category : 'accessing' }
XSNodeReader >> root [

	^ root
]

{ #category : 'handling - content' }
XSNodeReader >> startElement: anXSName attributes: anArray [

	| node |
	node := XSNode new
		        name: anXSName;
		        context: context;
		        line: self line;
		        column: self column;
		        yourself.
	anArray do: [ :each | node attribute: each key value: each value ].
	current ifNil: [ root := node ] ifNotNil: [ current addChild: node ].
	current := node
]

{ #category : 'handling' }
XSNodeReader >> text: aString [

	(aString allSatisfy: [ :each | each isSeparator ]) ifFalse: [ current hasText: true ]
]

{ #category : 'accessing' }
XSNodeReader >> uri: anObject [

	uri := anObject
]
