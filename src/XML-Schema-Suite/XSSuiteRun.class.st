"
I run tests of the suite of W3C and compare each answer with the expected one.

Tests that the suite marks as disputed, that have no fixed answer, or that hold only for version 1.1, are set apart. Every other test with a different answer needs an explanation, see XSSuiteExplanations.

	(XSSuiteRun on: (XSSuite in: 'xsdtests' asFileReference)) run; report
"
Class {
	#name : 'XSSuiteRun',
	#superclass : 'Object',
	#instVars : [
		'suite',
		'cases',
		'answers',
		'timeLimit',
		'reasons'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'running' }
XSSuiteRun >> answerFor: aCase [

	^ [ self schemaFor: aCase documents. 'valid' ] on: XSInvalidSchema do: [ :error | reasons at: aCase put: error problems. 'invalid' ]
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

{ #category : 'initialization' }
XSSuiteRun >> initialize [

	super initialize.
	answers := Dictionary new.
	reasons := Dictionary new.
	timeLimit := 30 seconds
]

{ #category : 'accessing' }
XSSuiteRun >> reasons [
	"The problems of each test that was found invalid."

	^ reasons
]

{ #category : 'running' }
XSSuiteRun >> run [
	"Run all tests that count."

	(cases reject: [ :each | each isApart ]) do: [ :each | self run: each ]
]

{ #category : 'running' }
XSSuiteRun >> run: aCase [

	^ answers at: aCase put: ([
			   [ self answerFor: aCase ]
				   on: Error
				   do: [ :error | error class name , ': ' , error messageText asString ] ]
			   valueWithin: timeLimit
			   onTimeout: [ 'no answer in time' ])
]

{ #category : 'running' }
XSSuiteRun >> schemaFor: aCollection [
	"Answer the schema of these documents. The files of the suite are the only ones that it can use."

	| loader |
	loader := XSSchemaLoader new
		          locator: (XSFileLocator new root: suite directory);
		          yourself.
	aCollection do: [ :each | loader loadAt: (XSUri forFile: (suite directory resolveString: each)) asString ].
	^ loader schema
]

{ #category : 'accessing' }
XSSuiteRun >> suite: aSuite [

	suite := aSuite.
	cases := aSuite cases
]
