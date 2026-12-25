"
I am signalled when a string is no value of a simple type. My rule is the name of the rule of the standard that the string breaks.

	[ XSBuiltInTypes integer valueOf: '1.5' ] on: XSInvalidValue do: [ :error | error rule ]. ""cvc-pattern-valid""
"
Class {
	#name : 'XSInvalidValue',
	#superclass : 'XSError',
	#instVars : [
		'rule'
	],
	#category : 'XML-Schema-Errors',
	#package : 'XML-Schema',
	#tag : 'Errors'
}

{ #category : 'signalling' }
XSInvalidValue class >> signalRule: aString because: aReason [

	^ self new
		  rule: aString;
		  signal: aReason
]

{ #category : 'accessing' }
XSInvalidValue >> rule [
	"The name of the rule of the standard that the string breaks."

	^ rule
]

{ #category : 'accessing' }
XSInvalidValue >> rule: aString [

	rule := aString
]
