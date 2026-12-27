"
I run the test suite of the W3C with the tests, the answers and the rules of XML Schema 1.1. My superclass says what the environment has to give.
"
Class {
	#name : 'XSSuite11Resource',
	#superclass : 'XSSuiteResource',
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'accessing' }
XSSuite11Resource >> suiteVersion [

	^ XSSuiteVersion v11
]
