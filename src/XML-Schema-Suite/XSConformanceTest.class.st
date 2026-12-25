"
I test this library against the test suite of the W3C. See XSSuiteResource for the environment that I need.

I fail when a test gives another answer than the expected one and no XSSuiteExplanation names it.
"
Class {
	#name : 'XSConformanceTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'accessing' }
XSConformanceTest class >> resources [

	^ { XSSuiteResource }
]

{ #category : 'accessing' }
XSConformanceTest >> defaultTimeLimit [
	"The resource runs the suite, which takes longer than a usual test."

	^ 30 minutes
]

{ #category : 'running' }
XSConformanceTest >> suiteRun [

	^ XSSuiteResource current suiteRun ifNil: [ self skip: 'The environment variable XSDTESTS names no suite' ]
]

{ #category : 'tests' }
XSConformanceTest >> testDifferencesHaveAnExplanation [

	self assertEmpty: (self suiteRun unexplained collect: [ :each | each key -> (self suiteRun answers at: each) ])
]

{ #category : 'tests' }
XSConformanceTest >> testExplanationsAreNeeded [
	"A test that gives the expected answer needs no explanation."

	| different named |
	different := self suiteRun differences collect: [ :each | each key ] as: Set.
	named := XSSuiteExplanation all flatCollect: [ :each | each tests ].
	self assertEmpty: (named reject: [ :each | different includes: each ])
]

{ #category : 'tests' }
XSConformanceTest >> testShare [
	"At least 99 of 100 tests give the expected answer. A part of the suite has all the differences and few of the other tests, so only the whole suite can say it."

	self suiteRun isWhole ifFalse: [ ^ self skip: 'Only a part of the suite runs' ].
	self assert: self suiteRun differences size * 100 <= self suiteRun answers size
]
