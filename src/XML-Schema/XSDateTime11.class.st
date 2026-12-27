"
I am a value of a date or time type of XML Schema 1.1. This version has a year 0, which is the year 1 before our era.
	(XSBuiltInTypes11 date valueOf: '0000-02-29') year. ""0""
"
Class {
	#name : 'XSDateTime11',
	#superclass : 'XSDateTime',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'computing' }
XSDateTime11 >> addSeconds: aNumber [
	"Change me to the moment that comes so many seconds later."

	| seconds |
	seconds := hour * 3600 + (minute * 60) + second + aNumber.
	self beDay: (self class dayNumberOfYear: year month: month day: day) + (seconds // 86400).
	seconds := seconds \\ 86400.
	self hour: seconds // 3600 minute: seconds \\ 3600 // 60 second: seconds \\ 60
]

{ #category : 'private' }
XSDateTime11 >> astronomicalYear [
	"Version 1.1 counts the years as calendars do, with a year 0."

	^ year ifNil: [ 1972 ]
]

{ #category : 'computing' }
XSDateTime11 >> beDay: anInteger [
	"Take the date with this number, see dayNumberOfYear:month:day: on my class. The years there begin in March, and 400 years have always the same number of days."

	| rest centuries fours years monthFromMarch cycle |
	rest := anInteger - 1.
	cycle := rest // 146097.
	rest := rest \\ 146097.
	centuries := rest // 36524 min: 3.
	rest := rest - (centuries * 36524).
	fours := rest // 1461.
	rest := rest \\ 1461.
	years := rest // 365 min: 3.
	rest := rest - (years * 365).
	monthFromMarch := rest * 5 + 2 // 153.
	day := rest - (monthFromMarch * 153 + 2 // 5) + 1.
	month := monthFromMarch + 2 \\ 12 + 1.
	year := cycle * 400 + (centuries * 100) + (fours * 4) + years + (month < 3
		         ifTrue: [ 1 ]
		         ifFalse: [ 0 ])
]

{ #category : 'computing' }
XSDateTime11 >> inTimeZone: anInteger [
	"Answer the same moment in another time zone. The argument counts minutes, and is nil for no time zone at all. A value without a time zone only gets the new one."

	| moment |
	(offset isNil or: [ anInteger isNil ]) ifTrue: [
			^ self copy
				  offset: anInteger;
				  yourself ].
	moment := self plus: (XSDuration months: 0 seconds: anInteger - offset * 60).
	template = 'Y-M-D' ifTrue: [
			moment := (self withTemplate: 'Y-M-DTt') plus: (XSDuration months: 0 seconds: anInteger - offset * 60).
			moment := moment withTemplate: template ].
	^ moment
		  offset: anInteger;
		  yourself
]

{ #category : 'computing' }
XSDateTime11 >> plus: aDuration [
	"Answer the moment after aDuration, in the same time zone. The months come first. When the new month is too short for the day, take its last day."

	| result total |
	year ifNil: [ ^ self timePlus: aDuration seconds ].
	result := self withTemplate: 'Y-M-DTt'.
	total := year * 12 + month - 1 + aDuration months.
	result
		year: total // 12;
		month: total \\ 12 + 1.
	result day: (day min: (self class daysInMonth: result month year: result year)).
	result addSeconds: aDuration seconds.
	^ result withTemplate: template
]

{ #category : 'computing' }
XSDateTime11 >> timePlus: aNumber [
	"A time of day begins again after 24 hours."

	| seconds |
	seconds := hour * 3600 + (minute * 60) + second + aNumber \\ 86400.
	^ self copy
		  hour: seconds // 3600 minute: seconds \\ 3600 // 60 second: seconds \\ 60;
		  yourself
]

{ #category : 'computing' }
XSDateTime11 >> withTemplate: aString [
	"Answer the value that has only the parts of me that aString names. See XSDateTimePrimitive for the form of aString. A date becomes its first moment."

	| result |
	result := self class template: aString.
	(aString includes: $Y) ifTrue: [ result year: year ].
	(aString includes: $M) ifTrue: [ result month: month ].
	(aString includes: $D) ifTrue: [ result day: day ].
	(aString includes: $t) ifTrue: [ result hour: (hour ifNil: [ 0 ]) minute: (minute ifNil: [ 0 ]) second: (second ifNil: [ 0 ]) ].
	^ result
		  offset: offset;
		  yourself
]

{ #category : 'private' }
XSDateTime11 >> yearAfter [

	^ year + 1
]
