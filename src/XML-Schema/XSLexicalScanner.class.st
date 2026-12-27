"
I read the fields of a date, a duration or a number from a string. My messages answer nil when the field is not there.

	(XSLexicalScanner on: '12:30') digits: 2. ""12""
"
Class {
	#name : 'XSLexicalScanner',
	#superclass : 'Object',
	#instVars : [
		'string',
		'position'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'instance creation' }
XSLexicalScanner class >> on: aString [

	^ self new setString: aString
]

{ #category : 'testing' }
XSLexicalScanner >> atEnd [

	^ position > string size
]

{ #category : 'scanning' }
XSLexicalScanner >> digitRun [
	"Answer all the digits that come next as a string, which can be empty."

	| start |
	start := position.
	[ self isAtDigit ] whileTrue: [ position := position + 1 ].
	^ string copyFrom: start to: position - 1
]

{ #category : 'scanning' }
XSLexicalScanner >> digits: anInteger [
	"Answer the number written with anInteger digits, or nil."

	| result |
	result := 0.
	anInteger timesRepeat: [
			self isAtDigit ifFalse: [ ^ nil ].
			result := result * 10 + (string at: position) digitValue.
			position := position + 1 ].
	^ result
]

{ #category : 'scanning' }
XSLexicalScanner >> fraction [
	"Answer the number after a decimal point as an exact fraction below 1, and 0 when there is no point. Answer nil for a point without digits."

	| digits |
	(self skip: $.) ifFalse: [ ^ 0 ].
	digits := self digitRun.
	^ digits ifNotEmpty: [ digits asInteger / (10 raisedTo: digits size) ] ifEmpty: [ nil ]
]

{ #category : 'testing' }
XSLexicalScanner >> isAtDigit [

	^ position <= string size and: [ (string at: position) between: $0 and: $9 ]
]

{ #category : 'scanning' }
XSLexicalScanner >> peek [

	^ string at: position ifAbsent: [ nil ]
]

{ #category : 'scanning' }
XSLexicalScanner >> peekAfterDigits [
	"Answer the character after the digits that come next, or nil at the end. Do not step over them."

	| index |
	index := position.
	[ index <= string size and: [ (string at: index) between: $0 and: $9 ] ] whileTrue: [ index := index + 1 ].
	^ string at: index ifAbsent: [ nil ]
]

{ #category : 'initialization' }
XSLexicalScanner >> setString: aString [

	string := aString.
	position := 1
]

{ #category : 'scanning' }
XSLexicalScanner >> skip: aCharacter [
	"Step over aCharacter and answer true when it comes next."

	self peek = aCharacter ifFalse: [ ^ false ].
	position := position + 1.
	^ true
]

{ #category : 'scanning' }
XSLexicalScanner >> timeZone [
	"Answer the minutes of a time zone. Answer nil when it is not a time zone."

	| sign hours minutes |
	(self skip: $Z) ifTrue: [ ^ 0 ].
	sign := (self skip: $+)
		        ifTrue: [ 1 ]
		        ifFalse: [
				        (self skip: $-) ifFalse: [ ^ nil ].
				        -1 ].
	hours := self digits: 2.
	(hours isNotNil and: [ self skip: $: ]) ifFalse: [ ^ nil ].
	minutes := self digits: 2.
	(minutes isNotNil and: [ minutes < 60 and: [ hours * 60 + minutes <= 840 ] ]) ifFalse: [ ^ nil ].
	^ hours * 60 + minutes * sign
]

{ #category : 'scanning' }
XSLexicalScanner >> unsignedInteger [
	"Answer the number written with all the digits that come next, or nil when there is none."

	| digits |
	digits := self digitRun.
	^ digits ifNotEmpty: [ digits asInteger ] ifEmpty: [ nil ]
]

{ #category : 'scanning' }
XSLexicalScanner >> year [
	"Answer a year of version 1.0, which is not 0, or nil."

	^ self yearWithZero ifNotNil: [ :year | year = 0 ifFalse: [ year ] ]
]

{ #category : 'scanning' }
XSLexicalScanner >> yearWithZero [
	"Answer a year, which has at least four digits and no zero in front of more than four. Answer nil for anything else."

	| isNegative digits year |
	isNegative := self skip: $-.
	digits := self digitRun.
	digits size < 4 ifTrue: [ ^ nil ].
	(digits size > 4 and: [ digits first = $0 ]) ifTrue: [ ^ nil ].
	year := digits asInteger.
	^ isNegative
		  ifTrue: [ year negated ]
		  ifFalse: [ year ]
]
