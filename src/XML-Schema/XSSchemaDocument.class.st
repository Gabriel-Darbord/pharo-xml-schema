"
I am one schema document: the tree of its elements and the namespace of its components.

A document without a target namespace takes the one of the document that includes it. The same file can then stand for several of us, one for each namespace.
"
Class {
	#name : 'XSSchemaDocument',
	#superclass : 'Object',
	#instVars : [
		'uri',
		'root',
		'targetNamespace',
		'isChameleon',
		'imports',
		'included',
		'normalizedUri'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSSchemaDocument >> blockDefault [

	^ root at: 'blockDefault' ifAbsent: [ '' ]
]

{ #category : 'accessing' }
XSSchemaDocument >> closure [
	"Answer me and all documents that I include or redefine, at any depth."

	| result waiting |
	result := OrderedCollection new.
	waiting := OrderedCollection with: self.
	[ waiting isEmpty ] whileFalse: [
			| document |
			document := waiting removeFirst.
			(result includes: document) ifFalse: [
					result add: document.
					waiting addAll: document included ] ].
	^ result
]

{ #category : 'accessing' }
XSSchemaDocument >> finalDefault [

	^ root at: 'finalDefault' ifAbsent: [ '' ]
]

{ #category : 'accessing' }
XSSchemaDocument >> imports [

	^ imports
]

{ #category : 'accessing' }
XSSchemaDocument >> included [

	^ included
]

{ #category : 'initialization' }
XSSchemaDocument >> initialize [

	super initialize.
	isChameleon := false.
	imports := Set new.
	included := OrderedCollection new
]

{ #category : 'testing' }
XSSchemaDocument >> isAt: aString [
	"Answer whether aString is my address, in the form that XSUri>>normalized gives."

	uri ifNil: [ ^ false ].
	normalizedUri ifNil: [ normalizedUri := (XSUri from: uri) normalized asString ].
	^ normalizedUri = aString
]

{ #category : 'accessing' }
XSSchemaDocument >> isChameleon [

	^ isChameleon
]

{ #category : 'accessing' }
XSSchemaDocument >> isChameleon: anObject [

	isChameleon := anObject
]

{ #category : 'resolving' }
XSSchemaDocument >> nameFor: aString [

	^ XSName namespace: targetNamespace localName: aString
]

{ #category : 'printing' }
XSSchemaDocument >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: uri;
		nextPut: $)
]

{ #category : 'testing' }
XSSchemaDocument >> qualifiesAttributes [

	^ (root at: 'attributeFormDefault') = 'qualified'
]

{ #category : 'testing' }
XSSchemaDocument >> qualifiesElements [

	^ (root at: 'elementFormDefault') = 'qualified'
]

{ #category : 'resolving' }
XSSchemaDocument >> resolve: aString at: aNode [
	"Answer the expanded name of a qualified name in aNode. In a document that took the namespace of another one, a name without a namespace gets that one too."

	| name |
	name := (aNode context resolve: aString) ifNil: [ ^ XSName localName: aString ].
	^ (isChameleon and: [ name hasNamespace not ])
		  ifTrue: [ self nameFor: name localName ]
		  ifFalse: [ name ]
]

{ #category : 'accessing' }
XSSchemaDocument >> root [

	^ root
]

{ #category : 'accessing' }
XSSchemaDocument >> root: aNode [

	root := aNode.
	root document: self
]

{ #category : 'testing' }
XSSchemaDocument >> sees: aNamespace [
	"Answer whether my names may refer to components of aNamespace: my own ones, imported ones, and those of the standard."

	^ aNamespace = targetNamespace or: [ (imports includes: aNamespace) or: [ aNamespace = XSName schemaNamespace ] ]
]

{ #category : 'accessing' }
XSSchemaDocument >> targetNamespace [

	^ targetNamespace
]

{ #category : 'accessing' }
XSSchemaDocument >> targetNamespace: anObject [

	targetNamespace := anObject
]

{ #category : 'accessing' }
XSSchemaDocument >> uri [

	^ uri
]

{ #category : 'accessing' }
XSSchemaDocument >> uri: anObject [

	uri := anObject
]
