"
I run the test suite of the W3C once for the tests of XSConformanceTest. The environment says what to run:

- XSDTESTS is the directory with a checkout of the suite. Without it I run nothing, and the tests are skipped.
- XSDTESTS_EVERY is a number. With 10, only one test of ten runs, and all tests that have an explanation.
- XSDTESTS_REPORT is a directory. When it is given, I write the pages about the conformance there.
"
Class {
	#name : 'XSSuiteResource',
	#superclass : 'TestResource',
	#instVars : [
		'run'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'private' }
XSSuiteResource >> environment: aString ifSet: aBlock [
	"An empty value counts as none."

	(OSEnvironment current at: aString ifAbsent: [ '' ]) ifNotEmpty: aBlock
]

{ #category : 'running' }
XSSuiteResource >> setUp [

	super setUp.
	self environment: 'XSDTESTS' ifSet: [ :path |
			run := XSSuiteRun on: (XSSuite in: path asFileReference version: self suiteVersion).
			self environment: 'XSDTESTS_EVERY' ifSet: [ :number | run every: number asInteger ].
			run run.
			self environment: 'XSDTESTS_REPORT' ifSet: [ :report | (XSSuiteReport on: run) writeIn: report asFileReference ] ]
]

{ #category : 'accessing' }
XSSuiteResource >> suiteRun [
	"The run, or nil when the environment names no suite."

	^ run
]

{ #category : 'accessing' }
XSSuiteResource >> suiteVersion [

	^ XSSuiteVersion v10
]
