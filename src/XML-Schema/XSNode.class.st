"
I am an element of a schema document, with the place where it stands. I am lighter than the nodes of XMLParser, and those do not know their line.

My attributes are those without a namespace, by their local names. The others are my foreignAttributes, by their expanded names. My context resolves the prefixes of qualified names.
"
Class {
	#name : 'XSNode',
	#superclass : 'Object',
	#instVars : [
		'name',
		'attributes',
		'foreignAttributes',
		'children',
		'parent',
		'context',
		'line',
		'column',
		'document',
		'hasText',
		'origin'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSNode >> addChild: aNode [

	aNode parent: self.
	children add: aNode
]

{ #category : 'accessing' }
XSNode >> at: aString [
	"The value of the attribute aString without spaces around it, or nil."

	^ (attributes at: aString ifAbsent: [ ^ nil ]) trimBoth
]

{ #category : 'accessing' }
XSNode >> at: aString ifAbsent: aBlock [

	^ (self has: aString)
		  ifTrue: [ self at: aString ]
		  ifFalse: aBlock
]

{ #category : 'accessing' }
XSNode >> attribute: anXSName value: aString [

	anXSName hasNamespace
		ifTrue: [ foreignAttributes at: anXSName put: aString ]
		ifFalse: [ attributes at: anXSName localName put: aString ]
]

{ #category : 'accessing' }
XSNode >> attributes [

	^ attributes
]

{ #category : 'accessing' }
XSNode >> attributes: anObject [

	attributes := anObject
]

{ #category : 'accessing' }
XSNode >> base [
	"The address that locations in me are relative to."

	| outer |
	outer := parent ifNil: [ self uri ] ifNotNil: [ parent base ].
	^ foreignAttributes
		  at: (XSName namespace: XSName xmlNamespace localName: 'base')
		  ifPresent: [ :own | XSUri resolve: own against: outer ]
		  ifAbsent: [ outer ]
]

{ #category : 'accessing' }
XSNode >> childNamed: aString [
	"Answer my first child with the local name aString, or nil."

	^ children detect: [ :each | each localName = aString ] ifNone: [ nil ]
]

{ #category : 'accessing' }
XSNode >> children [

	^ children
]

{ #category : 'accessing' }
XSNode >> children: aCollection [

	children := aCollection
]

{ #category : 'accessing' }
XSNode >> childrenNamed: aString [

	^ children select: [ :each | each localName = aString ]
]

{ #category : 'accessing' }
XSNode >> column [

	^ column
]

{ #category : 'accessing' }
XSNode >> column: anObject [

	column := anObject
]

{ #category : 'accessing' }
XSNode >> contents [
	"My children without annotations."

	^ children reject: [ :each | each localName = 'annotation' ]
]

{ #category : 'accessing' }
XSNode >> context [

	^ context
]

{ #category : 'accessing' }
XSNode >> context: anObject [

	context := anObject
]

{ #category : 'private' }
XSNode >> copyForOverride [
	"Answer a copy of me and all elements in me, which can stand in another document. It keeps the document that I was written in."

	| copy |
	copy := self copy.
	copy setOrigin: self origin children: (children collect: [ :each |
				 each copyForOverride
					 parent: copy;
					 yourself ]).
	^ copy
]

{ #category : 'accessing' }
XSNode >> document [
	"The schema document that I belong to. My root knows it."

	^ document ifNil: [ parent ifNotNil: [ document := parent document ] ]
]

{ #category : 'accessing' }
XSNode >> document: anObject [

	document := anObject
]

{ #category : 'accessing' }
XSNode >> flagAt: aString [
	"Answer the value of an attribute of the type boolean. It is false without the attribute."

	^ #( 'true' '1' ) includes: (self at: aString)
]

{ #category : 'accessing' }
XSNode >> foreignAttributes [

	^ foreignAttributes
]

{ #category : 'accessing' }
XSNode >> foreignAttributes: anObject [

	foreignAttributes := anObject
]

{ #category : 'testing' }
XSNode >> has: aString [
	"Answer whether I have the attribute aString."

	^ attributes includesKey: aString
]

{ #category : 'accessing' }
XSNode >> hasText [

	^ hasText
]

{ #category : 'accessing' }
XSNode >> hasText: anObject [

	hasText := anObject
]

{ #category : 'initialization' }
XSNode >> initialize [

	super initialize.
	attributes := Dictionary new.
	foreignAttributes := Dictionary new.
	children := OrderedCollection new.
	hasText := false
]

{ #category : 'testing' }
XSNode >> isSameAs: aNode [
	"Answer whether both of us were read from the same place of the same document. A document that is read twice, with an override and without, gives such elements."

	^ self uri isNotNil and: [ self uri = aNode uri and: [ line = aNode line and: [ column = aNode column ] ] ]
]

{ #category : 'testing' }
XSNode >> isSchemaElement [

	^ name namespace = XSName schemaNamespace
]

{ #category : 'accessing' }
XSNode >> line [

	^ line
]

{ #category : 'accessing' }
XSNode >> line: anObject [

	line := anObject
]

{ #category : 'accessing' }
XSNode >> literalAt: aString [
	"The value of the attribute aString as it is written, or nil."

	^ attributes at: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
XSNode >> localName [

	^ name localName
]

{ #category : 'accessing' }
XSNode >> name [

	^ name
]

{ #category : 'accessing' }
XSNode >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
XSNode >> origin [
	"The schema document that I was written in. After an override it is another one than my document."

	^ origin ifNil: [ self document ]
]

{ #category : 'accessing' }
XSNode >> parent [

	^ parent
]

{ #category : 'accessing' }
XSNode >> parent: anObject [

	parent := anObject
]

{ #category : 'printing' }
XSNode >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self localName.
	(self at: 'name') ifNotNil: [ :own |
			aStream
				space;
				nextPutAll: own ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
XSNode >> redefinition [
	"Answer me or the element around me that is a child of redefine, or nil."

	parent ifNil: [ ^ nil ].
	^ parent localName = 'redefine'
		  ifTrue: [ self ]
		  ifFalse: [ parent redefinition ]
]

{ #category : 'overriding' }
XSNode >> replaceChildren: aBlock [
	"Put what aBlock answers in the place of each of my children."

	children := children collect: [ :each |
			            (aBlock value: each)
				            parent: self;
				            yourself ]
]

{ #category : 'testing' }
XSNode >> sees: aNamespace [
	"Answer whether my names may refer to components of aNamespace, see XSSchemaDocument>>sees:."

	^ (self document sees: aNamespace) or: [ self origin sees: aNamespace ]
]

{ #category : 'private' }
XSNode >> setOrigin: aDocument children: aCollection [

	origin := aDocument.
	document := nil.
	parent := nil.
	children := aCollection
]

{ #category : 'accessing' }
XSNode >> uri [
	"The address of the document that I was written in."

	^ self origin ifNotNil: [ :found | found uri ]
]

{ #category : 'enumerating' }
XSNode >> withAllDo: aBlock [
	"Evaluate aBlock with me and all elements in me."

	aBlock value: self.
	children do: [ :each | each withAllDo: aBlock ]
]

{ #category : 'enumerating' }
XSNode >> withContentsDo: aBlock [
	"Evaluate aBlock with me and all elements in me, except annotations and what they hold. An annotation defines nothing, but it can have elements that look like definitions."

	self localName = 'annotation' ifTrue: [ ^ self ].
	aBlock value: self.
	children do: [ :each | each withContentsDo: aBlock ]
]
