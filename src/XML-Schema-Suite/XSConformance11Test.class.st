"
I test the version 1.1 of XML Schema against the test suite of the W3C. The list of the tests, the answers, the explanations and the pages with the results are other ones than for version 1.0.
"
Class {
	#name : 'XSConformance11Test',
	#superclass : 'XSConformanceTest',
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'accessing' }
XSConformance11Test class >> suiteResource [

	^ XSSuite11Resource
]
