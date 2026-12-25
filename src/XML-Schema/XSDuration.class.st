"
I am the value of the type duration: a number of months and a number of seconds, both with the same sign. The seconds are exact, as an integer or a fraction.

Not all durations can be compared, since a month has no fixed number of days. The message compare: answers nil in this case.

	(XSDuration fromString: 'P1M') compare: (XSDuration fromString: 'P30D'). ""nil""
	(XSDuration fromString: 'P1M') compare: (XSDuration fromString: 'P32D'). ""-1""
"
Class {
	#name : 'XSDuration',
	#superclass : 'Object',
	#instVars : [
		'months',
		'seconds'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'instance creation' }
XSDuration class >> fromString: aString [
	"Answer the duration for a lexical form such as P1Y2MT2H. Signal XSInvalidValue for any other string."

	^ XSBuiltInTypes duration valueOf: aString
]

{ #category : 'instance creation' }
XSDuration class >> months: anInteger seconds: aNumber [
	"The two numbers have the same sign, or one of them is 0."

	^ self new setMonths: anInteger seconds: aNumber
]

{ #category : 'comparing' }
XSDuration >> = anObject [

	^ self class = anObject class and: [ months = anObject months and: [ seconds = anObject seconds ] ]
]

{ #category : 'converting' }
XSDuration >> asDuration [
	"Answer a duration of Pharo. It has no months, so signal an error when I have some."

	months = 0 ifFalse: [ ^ XSError signal: 'A duration with months has no fixed length' ].
	^ Duration nanoSeconds: (seconds * 1000000000) truncated
]

{ #category : 'comparing' }
XSDuration >> compare: aDuration [
	"Answer -1, 0 or 1, or nil when no order is defined. One duration is less than another when it is so after adding both to each of four moments, which the standard has chosen for the greatest differences between months."

	| order |
	months = aDuration months ifTrue: [ ^ (seconds - aDuration seconds) sign ].
	order := nil.
	#( #( 1696 9 ) #( 1697 2 ) #( 1903 3 ) #( 1903 7 ) ) do: [ :each |
			| next |
			next := ((self secondsAfterYear: each first month: each last) - (aDuration secondsAfterYear: each first month: each last)) sign.
			(order isNil or: [ order = next ]) ifFalse: [ ^ nil ].
			order := next ].
	^ order
]

{ #category : 'comparing' }
XSDuration >> hash [

	^ months hash bitXor: seconds hash
]

{ #category : 'accessing' }
XSDuration >> months [

	^ months
]

{ #category : 'printing' }
XSDuration >> print: aNumber unit: aCharacter on: aStream [

	aNumber = 0 ifFalse: [
			aStream
				print: aNumber;
				nextPut: aCharacter ]
]

{ #category : 'printing' }
XSDuration >> printOn: aStream [
	"Print my lexical form."

	| rest whole |
	(months < 0 or: [ seconds < 0 ]) ifTrue: [ aStream nextPut: $- ].
	aStream nextPut: $P.
	self print: months abs // 12 unit: $Y on: aStream.
	self print: months abs \\ 12 unit: $M on: aStream.
	rest := seconds abs.
	self print: rest // 86400 unit: $D on: aStream.
	(months = 0 and: [ rest = 0 ]) ifTrue: [ ^ aStream nextPutAll: 'T0S' ].
	rest := rest \\ 86400.
	rest = 0 ifTrue: [ ^ self ].
	aStream nextPut: $T.
	self print: rest // 3600 unit: $H on: aStream.
	self print: rest \\ 3600 // 60 unit: $M on: aStream.
	whole := rest \\ 60.
	whole = 0 ifTrue: [ ^ self ].
	XSDateTime printSecond: whole padded: false on: aStream.
	aStream nextPut: $S
]

{ #category : 'accessing' }
XSDuration >> seconds [

	^ seconds
]

{ #category : 'comparing' }
XSDuration >> secondsAfterYear: aYear month: aMonth [
	"Answer the seconds on a time line at which I end, when I begin with the first day of aMonth."

	| total |
	total := aYear * 12 + aMonth - 1 + months.
	^ (XSDateTime dayNumberOfYear: total // 12 month: total \\ 12 + 1 day: 1) * 86400 + seconds
]

{ #category : 'initialization' }
XSDuration >> setMonths: anInteger seconds: aNumber [

	months := anInteger.
	seconds := aNumber
]
