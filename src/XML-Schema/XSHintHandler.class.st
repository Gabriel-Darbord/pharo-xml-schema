"
I collect the addresses of schema documents that an XML document names in xsi:schemaLocation and xsi:noNamespaceSchemaLocation. Each hint associates a namespace with an address.

	(XSHintHandler read: '<order xmlns:xsi=""http://www.w3.org/2001/XMLSchema-instance"" xsi:noNamespaceSchemaLocation=""order.xsd""/>') hints
"
Class {
	#name : 'XSHintHandler',
	#superclass : 'XSContentHandler',
	#instVars : [
		'hints',
		'problems',
		'seen',
		'lateHints'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'reading' }
XSHintHandler class >> read: aSource [
	"Answer a handler that has read the document in aSource, up to the place where it is no longer well-formed."

	| handler |
	handler := self reading: aSource.
	[ handler parseDocument ]
		on: XMLException , ZnCharacterEncodingError
		do: [ :error | error return ].
	^ handler
]

{ #category : 'handling' }
XSHintHandler >> addHint: aString for: aNamespace [
	"The same hint again says nothing new."

	| hint |
	hint := aNamespace -> aString.
	(hints includes: hint) ifTrue: [ ^ self ].
	(seen includes: aNamespace) ifFalse: [ ^ hints add: hint ].
	lateHints add: hint.
	problems add: ((XSProblem
			  rule: 'schema-loc'
			  reason:
				  ('The document names a schema for the namespace ''{1}'' after the first element or attribute of it' format: { aNamespace }))
			 line: self line;
			 column: self column;
			 yourself)
]

{ #category : 'handling' }
XSHintHandler >> addPairsOf: aString [

	(aString substrings: String space , String cr , String lf , String tab) pairsDo: [ :namespace :location |
		self addHint: location for: namespace ]
]

{ #category : 'handling - content' }
XSHintHandler >> endElement: anXSName [
	"Only the attributes count."

	
]

{ #category : 'accessing' }
XSHintHandler >> hints [

	^ hints
]

{ #category : 'initialization' }
XSHintHandler >> initialize [

	super initialize.
	hints := OrderedCollection new.
	lateHints := OrderedCollection new.
	problems := OrderedCollection new.
	seen := Set new
]

{ #category : 'accessing' }
XSHintHandler >> lateHints [
	"The hints that come after the first element or attribute of their namespace."

	^ lateHints
]

{ #category : 'accessing' }
XSHintHandler >> problems [
	"The hints that come too late. The standard says that a document has to name a schema before the first element or attribute of its namespace."

	^ problems
]

{ #category : 'handling - content' }
XSHintHandler >> startElement: anXSName attributes: anArray [

	anArray do: [ :each |
			each key = (XSName instance: 'schemaLocation') ifTrue: [ self addPairsOf: each value ].
			each key = (XSName instance: 'noNamespaceSchemaLocation') ifTrue: [ self addHint: each value trimBoth for: '' ] ].
	seen add: anXSName namespace.
	anArray do: [ :each | seen add: each key namespace ]
]

{ #category : 'handling' }
XSHintHandler >> text: aString [
	"Only the attributes count."

	
]
