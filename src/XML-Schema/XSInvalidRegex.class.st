"
I am signalled for a pattern that is no regular expression of XML Schema. I know the pattern and the position of the character that is wrong.

	[ XSRegex on: 'a**' ] on: XSInvalidRegex do: [ :error | error position ]. ""3""
"
Class {
	#name : 'XSInvalidRegex',
	#superclass : 'XSError',
	#instVars : [
		'pattern',
		'position'
	],
	#category : 'XML-Schema-Errors',
	#package : 'XML-Schema',
	#tag : 'Errors'
}

{ #category : 'signalling' }
XSInvalidRegex class >> signalFor: aPattern at: aPosition because: aReason [

	^ self new
		  setPattern: aPattern position: aPosition;
		  signal: (String streamContents: [ :stream |
					   stream << aReason << ', at character ' << aPosition printString << ' of the pattern ' << aPattern ])
]

{ #category : 'accessing' }
XSInvalidRegex >> pattern [

	^ pattern
]

{ #category : 'accessing' }
XSInvalidRegex >> position [
	"The index in the pattern of the character that is wrong. It is one more than the size when the pattern ends too early."

	^ position
]

{ #category : 'initialization' }
XSInvalidRegex >> setPattern: aString position: anInteger [

	pattern := aString.
	position := anInteger
]
