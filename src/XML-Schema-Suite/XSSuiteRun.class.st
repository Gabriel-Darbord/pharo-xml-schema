"
I run tests of the suite of W3C and compare each answer with the expected one.
Tests that the suite marks as disputed, that have no fixed answer, or that hold only for another version, are set apart. Every other test with a different answer needs an explanation, see XSSuiteExplanation.
When the schema of a document is refused, nothing was said about the document. So this never counts as the expected answer, also when the suite expects an invalid document.
	| run |
	run := (XSSuiteRun on: (XSSuite in: 'xsdtests' asFileReference version: XSSuiteVersion v11)) run.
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
		'locator',
		'explanations'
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
	"A refused schema is an answer of its own. It says nothing about the document."

	| schema report |
	schema := [ self schemaForDocument: aCase ]
		          on: XSInvalidSchema
		          do: [ :error |
				          reasons at: aCase put: error problems.
				          ^ 'invalid schema' ].
	report := schema validateFile: (suite directory resolveString: aCase documents first).
	report isValid ifTrue: [ ^ 'valid' ].
	reasons at: aCase put: report problems.
	^ self answerWithout: report problems
]

{ #category : 'running' }
XSSuiteRun >> answerForSchema: aCase [

	^ [
		  (self loaderFor: aCase documents) schema.
		  'valid' ]
		  on: XSInvalidSchema
		  do: [ :error |
				  reasons at: aCase put: error problems.
				  self answerWithout: error problems ]
]

{ #category : 'running' }
XSSuiteRun >> answerWithout: aCollection [
	"Answer why something was not accepted. A problem that leaves the question open is no reason to call it invalid."

	(aCollection allSatisfy: [ :each | each isOpen ]) ifFalse: [ ^ 'invalid' ].
	^ (aCollection anySatisfy: [ :each | each isUnsupported ])
		  ifTrue: [ 'unsupported' ]
		  ifFalse: [ 'limit' ]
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

{ #category : 'running' }
XSSuiteRun >> does: aLoader override: aString [

	| address |
	address := (XSUri from: aString) normalized asString.
	^ aLoader documents anySatisfy: [ :each | each overrides isNotEmpty and: [ each isAt: address ] ]
]

{ #category : 'accessing' }
XSSuiteRun >> every: anInteger [
	"Run only a part of the suite: one test of so many. The tests with an explanation always belong to it."

	cases := cases withIndexSelect: [ :each :index | index \\ anInteger = 0 or: [ (self explanationFor: each) isNotNil ] ]
]

{ #category : 'accessing' }
XSSuiteRun >> explanationFor: aCase [
	"Answer the explanation of the different answer to this test, or nil."

	^ explanations at: aCase key ifAbsent: [ nil ]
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
	"Answer a loader that has read these schema documents. A document that an earlier one overrides is not read again: that would bring back what it replaced."

	| loader |
	loader := (XSSchemaLoader version: suite version name)
		          locator: self locator;
		          yourself.
	aCollection do: [ :each |
			| address |
			address := self addressOf: each.
			(self does: loader override: address) ifFalse: [ loader loadAt: address ] ].
	^ loader
]

{ #category : 'accessing' }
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
				       handler lateHints.
				       file parent } ].
	(schemas includesKey: key) ifFalse: [
			schemas removeAll.
			schemas at: key put: (self newSchemaForDocument: aCase) ].
	^ schemas at: key
]

{ #category : 'accessing' }
XSSuiteRun >> suite [

	^ suite
]

{ #category : 'accessing' }
XSSuiteRun >> suite: aSuite [

	suite := aSuite.
	cases := aSuite cases.
	explanations := Dictionary new.
	aSuite version explanations do: [ :each | each tests do: [ :key | explanations at: key put: each ] ]
]

{ #category : 'accessing' }
XSSuiteRun >> unexplained [
	"The tests with another answer than the expected one that no explanation names. There should be none."

	^ self differences select: [ :each | (self explanationFor: each) isNil ]
]
