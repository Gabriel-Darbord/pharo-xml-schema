"
I validate documents against a schema. I get the elements of a document one after the other, from the parser while it reads (see XSDocumentHandler) or from a tree in memory (see XSTreeWalker). So a large document does not need to be in memory.

	(XSValidator on: schema)
		whenElementEnds: [ :element | element value ifNotNil: [ :value | value value traceCr ] ];
		validateFile: 'order.xml' asFileReference
"
Class {
	#name : 'XSValidator',
	#superclass : 'Object',
	#instVars : [
		'schema',
		'current',
		'problems',
		'uri',
		'counter',
		'identifiers',
		'references',
		'isComplete',
		'entities',
		'scopes',
		'elementBlock',
		'retention'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'instance creation' }
XSValidator class >> on: aSchema [

	^ self new setSchema: aSchema
]

{ #category : 'events' }
XSValidator >> addEntity: aString [
	"The document declares an unparsed entity with this name."

	entities add: aString
]

{ #category : 'identity' }
XSValidator >> addIdentifier: aSimpleValue owner: anInteger in: anAssessment attribute: aName [

	| known |
	known := identifiers at: aSimpleValue value ifAbsentPut: [ anInteger ].
	known = anInteger ifFalse: [
		anAssessment problem: 'cvc-id.2' reason: ('Two elements have the ID ''{1}''' format: { aSimpleValue value }) attribute: aName ]
]

{ #category : 'problems' }
XSValidator >> addProblem: aProblem [

	problems add: aProblem
]

{ #category : 'identity' }
XSValidator >> addReference: aSimpleValue in: anAssessment attribute: aName [
	"The element with this ID can still come."

	(identifiers includesKey: aSimpleValue value) ifTrue: [ ^ self ].
	references add: aSimpleValue value
		->
		(anAssessment newProblem: 'cvc-id.1' reason: ('No element has the ID ''{1}''' format: { aSimpleValue value }) attribute: aName)
]

{ #category : 'problems' }
XSValidator >> addReferenceProblem: aProblem [
	"What aProblem misses can be in a part of the document that I could not check. Then it says nothing new."

	isComplete ifTrue: [ self addProblem: aProblem ]
]

{ #category : 'problems' }
XSValidator >> beIncomplete [
	"An error made me skip a part of the document."

	isComplete := false
]

{ #category : 'identity' }
XSValidator >> checkEntity: aSimpleValue in: anAssessment attribute: aName [

	(entities includes: aSimpleValue value) ifFalse: [
			anAssessment
				problem: 'cvc-simple-type.2.1'
				reason: ('The document declares no unparsed entity {1}' format: { aSimpleValue value })
				attribute: aName ]
]

{ #category : 'accessing' }
XSValidator >> current [
	"What is known about the innermost open element."

	^ current
]

{ #category : 'events' }
XSValidator >> endDocument [

	references do: [ :each | (identifiers includesKey: each key) ifFalse: [ self addReferenceProblem: each value ] ]
]

{ #category : 'events' }
XSValidator >> endElement [

	| element |
	element := current.
	element end.
	scopes ifNotEmpty: [
			scopes do: [ :each | each leave: element ].
			scopes last element == element ifTrue: [
					scopes last end: self.
					scopes removeLast ].
			element passKeys ].
	current := element parent.
	elementBlock ifNotNil: [ elementBlock value: element ].
	^ element
]

{ #category : 'identity' }
XSValidator >> identify: aSimpleValue owner: anInteger in: anAssessment attribute: aName [
	"Remember the values of the types ID, IDREF and ENTITY. anInteger is the number of the element that an ID names."

	aSimpleValue atomsDo: [ :atom |
			atom type identityKind ifNotNil: [ :kind |
					kind = 'ID' ifTrue: [
							self
								addIdentifier: atom
								owner: anInteger
								in: anAssessment
								attribute: aName ].
					kind = 'IDREF' ifTrue: [ self addReference: atom in: anAssessment attribute: aName ].
					kind = 'ENTITY' ifTrue: [ self checkEntity: atom in: anAssessment attribute: aName ] ] ]
]

{ #category : 'initialization' }
XSValidator >> initialize [

	super initialize.
	self reset
]

{ #category : 'identity' }
XSValidator >> needsKeysOf: aConstraint [
	"Answer whether a keyref of an open element asks for the keys of aConstraint."

	^ scopes anySatisfy: [ :each | each needsKeysOf: aConstraint ]
]

{ #category : 'accessing' }
XSValidator >> problems [

	^ problems
]

{ #category : 'private' }
XSValidator >> read: aSource [

	| handler |
	handler := XSDocumentHandler reading: aSource.
	handler validator: self.
	[
		handler parseDocument.
		self endDocument ]
		on: XMLException , ZnCharacterEncodingError
		do: [ :error | self stopFor: error in: handler ]
]

{ #category : 'private' }
XSValidator >> report [

	^ XSReport new
		  uri: uri;
		  problems: (problems sorted: [ :a :b | a line < b line or: [ a line = b line and: [ a column <= b column ] ] ]);
		  yourself
]

{ #category : 'initialization' }
XSValidator >> reset [
	"Forget the last document, also when it stopped in the middle."

	current := nil.
	counter := 0.
	problems := OrderedCollection new.
	identifiers := Dictionary new.
	references := OrderedCollection new.
	entities := Set new.
	scopes := OrderedCollection new.
	isComplete := true.
	self retention end
]

{ #category : 'accessing' }
XSValidator >> retention [
	"What counts the content that is kept for assertions."

	^ retention ifNil: [ retention := XSRetention new ]
]

{ #category : 'accessing' }
XSValidator >> schema [

	^ schema
]

{ #category : 'initialization' }
XSValidator >> setSchema: aSchema [

	schema := aSchema
]

{ #category : 'events' }
XSValidator >> startElement: anXSName attributes: anArray context: aContext line: aLine column: aColumn [
	"An element begins. anArray associates the names of its attributes with their values."

	counter := counter + 1.
	current := schema version elementAssessmentClass new
		           setName: anXSName
		           parent: current
		           validator: self
		           serial: counter;
		           context: aContext line: aLine column: aColumn;
		           yourself.
	current start: anArray.
	(current declaration isNotNil and: [ current declaration identityConstraints isNotEmpty ]) ifTrue: [
		scopes addLast: (XSIdentityScope new setElement: current constraints: current declaration identityConstraints) ].
	scopes do: [ :each | each enter: current ]
]

{ #category : 'private' }
XSValidator >> stopFor: anError in: aHandler [
	"The document is not well-formed, so nothing after this place can be read."

	self addProblem: ((XSProblem rule: 'well-formed' reason: 'The document is not well-formed: ' , anError messageText asString)
			 uri: uri;
			 line: aHandler readingLine;
			 column: aHandler readingColumn;
			 yourself)
]

{ #category : 'events' }
XSValidator >> text: aString [

	current text: aString
]

{ #category : 'accessing' }
XSValidator >> uri [

	^ uri
]

{ #category : 'accessing' }
XSValidator >> uri: anObject [

	uri := anObject
]

{ #category : 'validating' }
XSValidator >> validate: aSource [
	"Validate the document in aSource while it is read. aSource is a string, bytes, or a stream of characters or bytes. Answer an XSReport."

	self reset.
	self read: aSource.
	^ self report
		  source: (aSource isStream ifFalse: [ aSource ]);
		  yourself
]

{ #category : 'validating' }
XSValidator >> validateFile: aFileReference [
	"Validate the document in a file while it is read. Answer an XSReport."

	| before |
	before := uri.
	uri := aFileReference pathString.
	^ [
	  (aFileReference binaryReadStreamDo: [ :stream | self validate: stream ])
		  source: aFileReference;
		  yourself ] ensure: [ uri := before ]
]

{ #category : 'validating' }
XSValidator >> validateTree: aNode [
	"Validate a document or an element of XMLParser. Answer an XSTreeReport."

	| walker |
	self reset.
	walker := XSTreeWalker new
		          validator: self;
		          yourself.
	walker walk: aNode.
	self endDocument.
	^ XSTreeReport new
		  uri: uri;
		  problems: problems;
		  assessments: walker assessments;
		  yourself
]

{ #category : 'accessing' }
XSValidator >> whenElementEnds: aBlock [
	"Evaluate aBlock with the XSElementAssessment of each element when the element ends, also when it has errors."

	elementBlock := aBlock
]
