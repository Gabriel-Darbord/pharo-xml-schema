"
I run tests of the suite of W3C and compare each answer with the expected one.

Tests that the suite marks as disputed, that have no fixed answer, or that hold only for version 1.1, are set apart. Every other test with a different answer needs an explanation, see XSSuiteExplanation.

	| run |
	run := (XSSuiteRun on: (XSSuite in: 'xsdtests' asFileReference)) run.
	(XSSuiteReport on: run) contents
"
Class {
	#name : 'XSSuiteRun',
	#superclass : 'Object',
	#instVars : [
		'suite',
		'cases',
		'answers',
		'timeLimit',
		'reasons',
		'schemas',
		'locator'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'instance creation' }
XSSuiteRun class >> on: aSuite [

	^ self new
		  suite: aSuite;
		  yourself
]

{ #category : 'running' }
XSSuiteRun >> addressOf: aPath [

	^ (XSUri forFile: (suite directory resolveString: aPath)) asString
]

{ #category : 'running' }
XSSuiteRun >> answerFor: aCase [

	^ aCase isSchema
		  ifTrue: [ self answerForSchema: aCase ]
		  ifFalse: [ self answerForDocument: aCase ]
]

{ #category : 'running' }
XSSuiteRun >> answerForDocument: aCase [
	"No document is valid against a schema that breaks a rule. But when the suite says that the schema is right, the test counts as different."

	| schema report |
	schema := [ self schemaForDocument: aCase ]
		          on: XSInvalidSchema
		          do: [ :error |
				          reasons at: aCase put: error problems.
				          ^ aCase hasValidSchema
					            ifTrue: [ 'invalid schema' ]
					            ifFalse: [ 'invalid' ] ].
	report := schema validateFile: (suite directory resolveString: aCase documents first).
	report isValid ifTrue: [ ^ 'valid' ].
	reasons at: aCase put: report problems.
	^ 'invalid'
]

{ #category : 'running' }
XSSuiteRun >> answerForSchema: aCase [

	^ [
		  (self loaderFor: aCase documents) schema.
		  'valid' ]
		  on: XSInvalidSchema
		  do: [ :error |
				  reasons at: aCase put: error problems.
				  'invalid' ]
]

{ #category : 'accessing' }
XSSuiteRun >> answers [
	"The answer to each test that ran: 'valid', 'invalid', or the text of an error."

	^ answers
]

{ #category : 'accessing' }
XSSuiteRun >> cases [

	^ cases
]

{ #category : 'accessing' }
XSSuiteRun >> cases: aCollection [
	"Run a part of the suite only."

	cases := aCollection
]

{ #category : 'accessing' }
XSSuiteRun >> differences [
	"The tests with another answer than the expected one."

	^ cases select: [ :each | (answers includesKey: each) and: [ (answers at: each) ~= each expected ] ]
]

{ #category : 'accessing' }
XSSuiteRun >> every: anInteger [
	"Run only a part of the suite: one test of so many. The tests with an explanation always belong to it."

	cases := cases withIndexSelect: [ :each :index | index \\ anInteger = 0 or: [ (XSSuiteExplanation for: each) isNotNil ] ]
]

{ #category : 'initialization' }
XSSuiteRun >> initialize [

	super initialize.
	answers := Dictionary new.
	reasons := Dictionary new.
	schemas := Dictionary new.
	timeLimit := 30 seconds
]

{ #category : 'accessing' }
XSSuiteRun >> isExpected: aCase [

	^ (answers at: aCase) = aCase expected
]

{ #category : 'testing' }
XSSuiteRun >> isWhole [
	"Answer whether all tests of the suite belong to me, and not only a part."

	^ cases size = suite cases size
]

{ #category : 'running' }
XSSuiteRun >> linkLocator [
	"The schema of the suite's own descriptions imports the one of XLink from the network. This is a small one with the attributes that it uses."

	^ XSMemoryLocator new
		  at: 'http://www.w3.org/XML/2008/06/xlink.xsd'
		  put:
			  '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" targetNamespace="http://www.w3.org/1999/xlink"><xs:attribute name="type" type="xs:NCName"/><xs:attribute name="href" type="xs:anyURI"/></xs:schema>';
		  yourself
]

{ #category : 'private' }
XSSuiteRun >> loaderFor: aCollection [
	"Answer a loader that has read these schema documents."

	| loader |
	loader := XSSchemaLoader new
		          locator: self locator;
		          yourself.
	aCollection do: [ :each | loader loadAt: (self addressOf: each) ].
	^ loader
]

{ #category : 'private' }
XSSuiteRun >> locator [
	"The files of the suite are the only ones that it can use, and nothing comes from the network."

	^ locator ifNil: [ locator := (XSExactFileLocator root: suite directory) , self linkLocator ]
]

{ #category : 'running' }
XSSuiteRun >> newSchemaForDocument: aCase [

	| loader |
	loader := self loaderFor: aCase schemaDocuments.
	(suite directory resolveString: aCase documents first) binaryReadStreamDo: [ :stream |
		loader loadHintsIn: stream at: (self addressOf: aCase documents first) ].
	^ loader schema
]

{ #category : 'accessing' }
XSSuiteRun >> reasons [
	"The problems of each test that was found invalid."

	^ reasons
]

{ #category : 'running' }
XSSuiteRun >> run [
	"Run all tests that count."

	cases do: [ :each | each isApart ifFalse: [ self run: each ] ]
]

{ #category : 'running' }
XSSuiteRun >> run: aCase [

	^ answers at: aCase put: ([
			   [ self answerFor: aCase ]
				   on: Error
				   do: [ :error | String streamContents: [ :stream | stream << error class name << ': ' << error messageText asString ] ] ]
			   valueWithin: timeLimit
			   onTimeout: [ 'no answer in time' ])
]

{ #category : 'running' }
XSSuiteRun >> schemaForDocument: aCase [
	"The schema is that of the group. A document can name more schema documents. Many documents use the same ones, so the last schema is kept."

	| file key |
	file := suite directory resolveString: aCase documents first.
	key := file binaryReadStreamDo: [ :stream |
			       | handler |
			       handler := XSHintHandler read: stream.
			       {
				       aCase schemaDocuments.
				       handler hints.
				       handler problems size.
				       file parent } ].
	(schemas includesKey: key) ifFalse: [
			schemas removeAll.
			schemas at: key put: (self newSchemaForDocument: aCase) ].
	^ schemas at: key
]

{ #category : 'accessing' }
XSSuiteRun >> suite: aSuite [

	suite := aSuite.
	cases := aSuite cases
]

{ #category : 'accessing' }
XSSuiteRun >> unexplained [
	"The tests with another answer than the expected one that no explanation names. There should be none."

	^ self differences select: [ :each | (XSSuiteExplanation for: each) isNil ]
]
