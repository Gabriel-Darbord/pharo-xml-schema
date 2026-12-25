"
I read XML and give each element with its expanded name, its attributes, its namespaces and its place to my subclasses.

They implement startElement:attributes:, endElement: and text:. The attributes come as an array of associations from an XSName to a string, in the order of the document.
"
Class {
	#name : 'XSContentHandler',
	#superclass : 'SAXHandler',
	#instVars : [
		'context',
		'contexts',
		'pending',
		'names',
		'tokenizer'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
XSContentHandler class >> reading: aSource [
	"Answer a new handler that reads aSource: a string, a byte array, or a stream of characters or bytes. The bytes are decoded as the document declares."

	| stream |
	stream := aSource isStream
		          ifTrue: [ aSource ]
		          ifFalse: [ aSource readStream ].
	^ self on: (stream isBinary
			   ifTrue: [ XMLDecodingReadStreamAdapter nonDecodingOn: stream ]
			   ifFalse: [ stream ])
]

{ #category : 'private' }
XSContentHandler >> attributeNamed: aString [

	| index |
	index := aString indexOf: $:.
	^ index = 0
		  ifTrue: [ self nameIn: '' named: aString ]
		  ifFalse: [ self nameIn: (context namespaceForPrefix: (aString first: index - 1)) named: (aString allButFirst: index) ]
]

{ #category : 'private' }
XSContentHandler >> attributesFrom: aDictionary [

	| result index |
	aDictionary isEmpty ifTrue: [ ^ #(  ) ].
	result := Array new: aDictionary size.
	index := 0.
	aDictionary keysAndValuesDo: [ :key :value | result at: (index := index + 1) put: (self attributeNamed: key) -> value ].
	^ result
]

{ #category : 'handling - content' }
XSContentHandler >> characters: aString [

	self text: aString
]

{ #category : 'accessing' }
XSContentHandler >> column [
	"The column of the current tag."

	^ tokenizer tagColumn
]

{ #category : 'accessing' }
XSContentHandler >> context [

	^ context
]

{ #category : 'defaults' }
XSContentHandler >> driverClass [

	^ XSParserDriver
]

{ #category : 'handling - content' }
XSContentHandler >> endElement: anXSName [

	self subclassResponsibility
]

{ #category : 'handling - content' }
XSContentHandler >> endElement: aQualifiedName prefix: aPrefix uri: aString localName: aLocalName [

	self endElement: (self nameIn: aString named: aLocalName).
	context := contexts removeLast
]

{ #category : 'handling - content' }
XSContentHandler >> ignorableWhitespace: aString [

	self text: aString
]

{ #category : 'initialization' }
XSContentHandler >> initialize [

	super initialize.
	context := XSNamespaceContext new.
	contexts := OrderedCollection new.
	names := Dictionary new
]

{ #category : 'initialization' }
XSContentHandler >> initializeParser: aParser [

	super initializeParser: aParser.
	tokenizer := aParser driver tokenizer
]

{ #category : 'accessing' }
XSContentHandler >> line [
	"The line of the current tag."

	^ tokenizer tagLine
]

{ #category : 'private' }
XSContentHandler >> nameIn: aNamespace named: aString [
	"Answer the expanded name. The same name is made only once."

	^ (names at: aNamespace ifAbsentPut: [ Dictionary new ])
		  at: aString
		  ifAbsentPut: [ XSName namespace: aNamespace localName: aString ]
]

{ #category : 'initialization' }
XSContentHandler >> on: aStream [

	super on: aStream.
	self isValidating: false.
	self usesNamespaces: true.
	self documentReadLimit: nil
]

{ #category : 'handling - content' }
XSContentHandler >> startElement: anXSName attributes: anArray [

	self subclassResponsibility
]

{ #category : 'handling - content' }
XSContentHandler >> startElement: aQualifiedName prefix: aPrefix uri: aString localName: aLocalName attributes: aDictionary [

	contexts addLast: context.
	pending ifNotNil: [
			context := context extendedWith: pending.
			pending := nil ].
	self startElement: (self nameIn: aString named: aLocalName) attributes: (self attributesFrom: aDictionary)
]

{ #category : 'handling - content' }
XSContentHandler >> startPrefixMapping: aPrefix uri: aString [

	pending ifNil: [ pending := Dictionary new ].
	pending at: aPrefix put: aString
]

{ #category : 'handling' }
XSContentHandler >> text: aString [

	self subclassResponsibility
]
