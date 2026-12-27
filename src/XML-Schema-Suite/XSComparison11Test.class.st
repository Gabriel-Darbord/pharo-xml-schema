"
I write the answers for the comparison with the Python library xmlschema. CI runs me between the two steps of comparison/version11.py. Without the variable XSCOMPARISON I am skipped.

	OSEnvironment current at: 'XSCOMPARISON' put: '/tmp/work'.
	XSComparison11Test buildSuite run
"
Class {
	#name : 'XSComparison11Test',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Suite-Comparison',
	#package : 'XML-Schema-Suite',
	#tag : 'Comparison'
}

{ #category : 'accessing' }
XSComparison11Test >> defaultTimeLimit [

	^ 10 minutes
]

{ #category : 'tests' }
XSComparison11Test >> testAnswers [
	"XSCOMPARISON names the directory that comparison/version11.py has made. The same program then compares my answers with those of xmlschema."

	| directory |
	directory := OSEnvironment current at: 'XSCOMPARISON' ifAbsent: [ ^ self skip: 'XSCOMPARISON names no directory' ].
	directory := directory asFileReference.
	(XSComparison11 in: directory) run.
	self denyEmpty: directory directories.
	directory directories do: [ :each |
		self assert: (each / 'pharo.txt') contents lines size equals: (each / 'documents.txt') contents lines size ]
]
