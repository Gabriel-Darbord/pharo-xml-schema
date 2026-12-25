"
I pass the elements of a tree of XMLParser on to an XSValidator, and tell the report which assessment belongs to which element.
"
Class {
	#name : 'XSTreeWalker',
	#superclass : 'Object',
	#instVars : [
		'validator',
		'names',
		'assessments'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'accessing' }
XSTreeWalker >> assessments [
	"What the validator found out, by the elements of the tree."

	^ assessments
]

{ #category : 'walking' }
XSTreeWalker >> attributesOf: anElement [

	^ Array streamContents: [ :stream |
			  anElement attributeNodesDo: [ :each |
				  (each name = 'xmlns' or: [ each name beginsWith: 'xmlns:' ]) ifFalse: [ stream nextPut: (self nameOf: each) -> each value ] ] ]
]

{ #category : 'walking' }
XSTreeWalker >> context: aContext in: anElement [

	| prefixes |
	prefixes := anElement declaredPrefixes.
	prefixes ifEmpty: [ ^ aContext ].
	^ aContext extendedWith: (prefixes collect: [ :each | each -> (anElement resolvePrefix: each) ] as: Dictionary)
]

{ #category : 'walking' }
XSTreeWalker >> contextOf: anElement [
	"The namespaces that the elements around anElement declare count for it too."

	| parent |
	parent := anElement parent.
	^ self
		  context: ((parent isNotNil and: [ parent isElement ])
				   ifTrue: [ self contextOf: parent ]
				   ifFalse: [ XSNamespaceContext new ])
		  in: anElement
]

{ #category : 'initialization' }
XSTreeWalker >> initialize [

	super initialize.
	names := Dictionary new.
	assessments := IdentityDictionary new
]

{ #category : 'walking' }
XSTreeWalker >> nameOf: aNode [
	"Answer the expanded name. The same name is made only once."

	| space |
	space := aNode namespaceURI ifNil: [ '' ].
	^ (names at: space ifAbsentPut: [ Dictionary new ])
		  at: aNode localName
		  ifAbsentPut: [ XSName namespace: space localName: aNode localName ]
]

{ #category : 'accessing' }
XSTreeWalker >> validator: aValidator [

	validator := aValidator
]

{ #category : 'walking' }
XSTreeWalker >> walk: aNode [
	"Pass on a document or an element."

	aNode isDocument ifFalse: [ ^ self walkElement: aNode in: (self contextOf: aNode) ].
	aNode doctypeDefinition ifNotNil: [ :definition | definition unparsedEntities keysDo: [ :each | validator addEntity: each ] ].
	aNode root ifNotNil: [ :root | self walkElement: root in: (self contextOf: root) ]
]

{ #category : 'walking' }
XSTreeWalker >> walkElement: anElement in: aContext [

	validator
		startElement: (self nameOf: anElement)
		attributes: (self attributesOf: anElement)
		context: aContext
		line: nil
		column: nil.
	anElement nodes do: [ :each |
			each isElement ifTrue: [ self walkElement: each in: (self context: aContext in: each) ].
			each isStringNode ifTrue: [ validator text: each string ] ].
	assessments at: anElement put: validator endElement
]
