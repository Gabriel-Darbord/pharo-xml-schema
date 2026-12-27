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

	^ { self suiteResource }
]

{ #category : 'accessing' }
XSConformanceTest class >> suiteResource [

	^ XSSuiteResource
]

{ #category : 'accessing' }
XSConformanceTest >> defaultTimeLimit [
	"The resource runs the suite, which takes longer than a usual test."

	^ 30 minutes
]

{ #category : 'running' }
XSConformanceTest >> suiteRun [

	^ self class suiteResource current suiteRun ifNil: [ self skip: 'The environment variable XSDTESTS names no suite' ]
]

{ #category : 'tests' }
XSConformanceTest >> testDifferencesHaveAnExplanation [

	self assertEmpty: (self suiteRun unexplained collect: [ :each | each key -> (self suiteRun answers at: each) ])
]

{ #category : 'tests' }
XSConformanceTest >> testEveryTestHasAnAnswer [

	| run |
	run := self suiteRun.
	self assertEmpty: (run cases reject: [ :each | each isApart or: [ run answers includesKey: each ] ])
]

{ #category : 'tests' }
XSConformanceTest >> testExplanationsAreNeeded [
	"A test that gives the expected answer needs no explanation."

	| different named |
	different := self suiteRun differences collect: [ :each | each key ] as: Set.
	named := self suiteRun suite version explanations flatCollect: [ :each | each tests ].
	self assertEmpty: (named reject: [ :each | different includes: each ])
]

{ #category : 'tests' }
XSConformanceTest >> testListIsTheOneOfAnotherReader [
	"The figures and the fingerprint come from comparison/manifest.py. So no test can leave the list, come, or change its answer without being seen."

	| suite schemas |
	suite := self suiteRun suite.
	schemas := suite countedCases count: [ :each | each isSchema ].
	self assert: schemas equals: suite version schemaCount.
	self assert: suite countedCases size - schemas equals: suite version documentCount.
	self assert: suite fingerprint equals: suite version fingerprint
]

{ #category : 'tests' }
XSConformanceTest >> testShare [
	"At least 99 of 100 tests give the expected answer. A part of the suite has all the differences and few of the other tests, so only the whole suite can say it."

	self suiteRun isWhole ifFalse: [ ^ self skip: 'Only a part of the suite runs' ].
	self assert: self suiteRun differences size * 100 <= self suiteRun answers size
]
