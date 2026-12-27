"
I am one test of the suite of W3C, read for one version of the standard: a schema, or a document with its schema, and the expected answer.
My kind is 'schema' or 'instance'. My expected answer is 'valid' or 'invalid', 'indeterminate' when the suite does not decide, and nil when I do not hold for the version.
	(XSSuite in: 'xsdtests' asFileReference version: XSSuiteVersion v11) countedCases first expected
"
Class {
	#name : 'XSSuiteCase',
	#superclass : 'Object',
	#instVars : [
		'contributor',
		'set',
		'group',
		'name',
		'kind',
		'documents',
		'expected',
		'status',
		'schemaCase',
		'version'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'accessing' }
XSSuiteCase >> contributor [

	^ contributor
]

{ #category : 'accessing' }
XSSuiteCase >> contributor: anObject [

	contributor := anObject
]

{ #category : 'accessing' }
XSSuiteCase >> documents [

	^ documents
]

{ #category : 'accessing' }
XSSuiteCase >> documents: anObject [

	documents := anObject
]

{ #category : 'accessing' }
XSSuiteCase >> expected [

	^ expected
]

{ #category : 'accessing' }
XSSuiteCase >> expected: anObject [

	expected := anObject
]

{ #category : 'accessing' }
XSSuiteCase >> group [

	^ group
]

{ #category : 'accessing' }
XSSuiteCase >> group: anObject [

	group := anObject
]

{ #category : 'testing' }
XSSuiteCase >> isApart [
	"Answer whether no answer can be asked of me. See reasonApart."

	^ self reasonApart isNotNil
]

{ #category : 'testing' }
XSSuiteCase >> isSchema [

	^ kind = 'schema'
]

{ #category : 'accessing' }
XSSuiteCase >> key [
	"A name of mine that no other test has."

	^ '/' join: {
			  set.
			  group.
			  name.
			  kind }
]

{ #category : 'accessing' }
XSSuiteCase >> kind [

	^ kind
]

{ #category : 'accessing' }
XSSuiteCase >> kind: anObject [

	kind := anObject
]

{ #category : 'accessing' }
XSSuiteCase >> name [

	^ name
]

{ #category : 'accessing' }
XSSuiteCase >> name: anObject [

	name := anObject
]

{ #category : 'printing' }
XSSuiteCase >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self key;
		nextPut: $)
]

{ #category : 'accessing' }
XSSuiteCase >> reasonApart [
	"Answer why I do not count, or nil."

	expected ifNil: [ ^ version reasonApart ].
	(status beginsWith: 'disputed') ifTrue: [ ^ 'marked as ' , status ].
	^ (#( 'valid' 'invalid' ) includes: expected) ifFalse: [ 'no fixed answer: ' , expected ]
]

{ #category : 'accessing' }
XSSuiteCase >> schemaCase [
	"The test of the schema that my document belongs to, or nil when the document names its schema itself."

	^ schemaCase
]

{ #category : 'accessing' }
XSSuiteCase >> schemaCase: aCase [

	schemaCase := aCase
]

{ #category : 'accessing' }
XSSuiteCase >> schemaDocuments [

	^ schemaCase ifNil: [ #(  ) ] ifNotNil: [ schemaCase documents ]
]

{ #category : 'accessing' }
XSSuiteCase >> set [

	^ set
]

{ #category : 'accessing' }
XSSuiteCase >> set: anObject [

	set := anObject
]

{ #category : 'accessing' }
XSSuiteCase >> status [

	^ status
]

{ #category : 'accessing' }
XSSuiteCase >> status: anObject [

	status := anObject
]

{ #category : 'accessing' }
XSSuiteCase >> version [
	"The version that I was read for, an XSSuiteVersion."

	^ version
]

{ #category : 'initialization' }
XSSuiteCase >> version: aSuiteVersion [

	version := aSuiteVersion
]
