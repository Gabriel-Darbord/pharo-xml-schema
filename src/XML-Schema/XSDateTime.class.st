"
I am the value of the types dateTime, time, date, gYearMonth, gYear, gMonthDay, gDay and gMonth.

My fields are nil when the type does not have them. The second is exact, as an integer or a fraction. The offset is the time zone in minutes, or nil when the value has none. The year -1 is the year before the year 1, as version 1.0 of the standard says.

A value with a time zone and one without cannot always be compared. The message compare: answers nil in this case.

	(XSDateTime dateTime: '2000-01-15T12:00:00Z') compare: (XSDateTime dateTime: '2000-01-15T13:00:00'). ""nil""

I convert to the classes of Pharo with asDateAndTime, asDate and asTime.
"
Class {
	#name : 'XSDateTime',
	#superclass : 'Object',
	#instVars : [
		'template',
		'year',
		'month',
		'day',
		'hour',
		'minute',
		'second',
		'offset'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'instance creation' }
XSDateTime class >> dateTime: aString [
	"Answer the value of a literal of the type dateTime. Signal XSInvalidValue for any other string."

	^ XSBuiltInTypes dateTime valueOf: aString
]

{ #category : 'calendar' }
XSDateTime class >> dayNumberOfYear: aYear month: aMonth day: aDay [
	"Answer the number of the day in the Gregorian calendar. Count the year from March, so that the leap day comes last. Then the first day of each month is a linear function of the month."

	| year month |
	year := aMonth < 3
		        ifTrue: [ aYear - 1 ]
		        ifFalse: [ aYear ].
	month := aMonth - 3 \\ 12.
	^ year * 365 + (year // 4) - (year // 100) + (year // 400) + (month * 153 + 2 // 5) + aDay
]

{ #category : 'calendar' }
XSDateTime class >> daysInMonth: aMonth year: aYear [

	aMonth = 2 ifFalse: [ ^ #( 31 0 31 30 31 30 31 31 30 31 30 31 ) at: aMonth ].
	^ (aYear \\ 4 = 0 and: [ aYear \\ 100 ~= 0 or: [ aYear \\ 400 = 0 ] ])
		  ifTrue: [ 29 ]
		  ifFalse: [ 28 ]
]

{ #category : 'printing' }
XSDateTime class >> printSecond: aNumber padded: aBoolean on: aStream [
	"Print the seconds with all their decimals. They are exact, since they come from a decimal."

	| fraction |
	aNumber truncated
		printOn: aStream
		base: 10
		length: (aBoolean
				 ifTrue: [ 2 ]
				 ifFalse: [ 1 ])
		padded: true.
	fraction := aNumber - aNumber truncated.
	fraction = 0 ifTrue: [ ^ self ].
	aStream nextPut: $..
	[ fraction = 0 ] whileFalse: [
			fraction := fraction * 10.
			aStream print: fraction truncated.
			fraction := fraction - fraction truncated ]
]

{ #category : 'instance creation' }
XSDateTime class >> template: aString [

	^ self new setTemplate: aString
]

{ #category : 'comparing' }
XSDateTime >> = anObject [
	"Two values are equal when they are the same moment. Values with and without a time zone are never equal."

	^ self class = anObject class and: [
			  template = anObject template and: [
				  self hasTimeZone = anObject hasTimeZone and: [ self secondsOnTimeline = anObject secondsOnTimeline ] ] ]
]

{ #category : 'converting' }
XSDateTime >> asDate [
	"Answer the date of Pharo with my year, month and day."

	^ Date year: self astronomicalYear month: month day: day
]

{ #category : 'converting' }
XSDateTime >> asDateAndTime [
	"Answer the moment of Pharo, in UTC when I have no time zone. Parts of a nanosecond are cut off."

	^ DateAndTime
		  year: self astronomicalYear
		  month: (month ifNil: [ 1 ])
		  day: (day ifNil: [ 1 ])
		  hour: (hour ifNil: [ 0 ])
		  minute: (minute ifNil: [ 0 ])
		  second: (second ifNil: [ 0 ]) truncated
		  nanoSecond: ((second ifNil: [ 0 ]) fractionPart * 1000000000) truncated
		  offset: (Duration minutes: (offset ifNil: [ 0 ]))
]

{ #category : 'converting' }
XSDateTime >> asTime [
	"Answer the time of Pharo with my hour, minute and second."

	^ Time
		  hour: hour
		  minute: minute
		  second: second truncated
		  nanoSecond: (second fractionPart * 1000000000) truncated
]

{ #category : 'private' }
XSDateTime >> astronomicalYear [
	"The standard has no year 0, but calendars are easier to compute with one."

	year ifNil: [ ^ 1972 ].
	^ year < 0
		  ifTrue: [ year + 1 ]
		  ifFalse: [ year ]
]

{ #category : 'comparing' }
XSDateTime >> compare: aDateTime [
	"Answer -1, 0 or 1, or nil when no order is defined. When only one of the two has a time zone, the other one can be up to 14 hours earlier or later than it seems."

	| difference |
	difference := self secondsOnTimeline - aDateTime secondsOnTimeline.
	self hasTimeZone = aDateTime hasTimeZone ifTrue: [ ^ difference sign ].
	^ difference abs > (14 * 3600) ifTrue: [ difference sign ]
]

{ #category : 'accessing' }
XSDateTime >> day [

	^ day
]

{ #category : 'accessing' }
XSDateTime >> day: anInteger [

	day := anInteger
]

{ #category : 'testing' }
XSDateTime >> hasPossibleDay [
	"Answer whether my month has my day. Without a year, the month is one of a leap year, and without a month it has 31 days."

	month ifNotNil: [ (month between: 1 and: 12) ifFalse: [ ^ false ] ].
	^ day isNil or: [ day between: 1 and: (self class daysInMonth: (month ifNil: [ 1 ]) year: self astronomicalYear) ]
]

{ #category : 'testing' }
XSDateTime >> hasTimeZone [

	^ offset isNotNil
]

{ #category : 'comparing' }
XSDateTime >> hash [

	^ self secondsOnTimeline hash
]

{ #category : 'accessing' }
XSDateTime >> hour [

	^ hour
]

{ #category : 'accessing' }
XSDateTime >> hour: anHour minute: aMinute second: aNumber [

	hour := anHour.
	minute := aMinute.
	second := aNumber
]

{ #category : 'accessing' }
XSDateTime >> minute [

	^ minute
]

{ #category : 'accessing' }
XSDateTime >> month [

	^ month
]

{ #category : 'accessing' }
XSDateTime >> month: anInteger [

	month := anInteger
]

{ #category : 'converting' }
XSDateTime >> nextDay [
	"Change my date to the day after it."

	day := day + 1.
	day <= (self class daysInMonth: month year: self astronomicalYear) ifTrue: [ ^ self ].
	day := 1.
	month := month \\ 12 + 1.
	month = 1 ifTrue: [ year := self yearAfter ]
]

{ #category : 'accessing' }
XSDateTime >> offset [
	"The time zone in minutes, or nil."

	^ offset
]

{ #category : 'accessing' }
XSDateTime >> offset: anInteger [

	offset := anInteger
]

{ #category : 'printing' }
XSDateTime >> printOn: aStream [
	"Print my lexical form."

	template do: [ :each |
			each
				caseOf: {
						([ $Y ] -> [ self printYearOn: aStream ]).
						([ $M ] -> [
							 month
								 printOn: aStream
								 base: 10
								 length: 2
								 padded: true ]).
						([ $D ] -> [
							 day
								 printOn: aStream
								 base: 10
								 length: 2
								 padded: true ]).
						([ $t ] -> [ self printTimeOn: aStream ]) }
				otherwise: [ aStream nextPut: each ] ].
	self printTimeZoneOn: aStream
]

{ #category : 'printing' }
XSDateTime >> printTimeOn: aStream [

	hour
		printOn: aStream
		base: 10
		length: 2
		padded: true.
	aStream nextPut: $:.
	minute
		printOn: aStream
		base: 10
		length: 2
		padded: true.
	aStream nextPut: $:.
	self class printSecond: second padded: true on: aStream
]

{ #category : 'printing' }
XSDateTime >> printTimeZoneOn: aStream [

	offset ifNil: [ ^ self ].
	offset = 0 ifTrue: [ ^ aStream nextPut: $Z ].
	aStream nextPut: (offset < 0
			 ifTrue: [ $- ]
			 ifFalse: [ $+ ]).
	offset abs // 60
		printOn: aStream
		base: 10
		length: 2
		padded: true.
	aStream nextPut: $:.
	offset abs \\ 60
		printOn: aStream
		base: 10
		length: 2
		padded: true
]

{ #category : 'printing' }
XSDateTime >> printYearOn: aStream [

	year < 0 ifTrue: [ aStream nextPut: $- ].
	year abs
		printOn: aStream
		base: 10
		length: 4
		padded: true
]

{ #category : 'accessing' }
XSDateTime >> second [

	^ second
]

{ #category : 'comparing' }
XSDateTime >> secondsOnTimeline [
	"Answer my first moment as a number of seconds, in UTC when I have a time zone. For the fields that I do not have, take the leap year 1972 and the month December, which has 31 days."

	| days |
	days := self class
		        dayNumberOfYear: self astronomicalYear
		        month: (month ifNil: [ year ifNil: [ 12 ] ifNotNil: [ 1 ] ])
		        day: (day ifNil: [ 1 ]).
	^ days * 86400 + ((hour ifNil: [ 0 ]) * 3600) + ((minute ifNil: [ 0 ]) - (offset ifNil: [ 0 ]) * 60) + (second ifNil: [ 0 ])
]

{ #category : 'initialization' }
XSDateTime >> setTemplate: aString [

	template := aString
]

{ #category : 'accessing' }
XSDateTime >> template [
	"The form of my type. See XSDateTimePrimitive."

	^ template
]

{ #category : 'accessing' }
XSDateTime >> year [

	^ year
]

{ #category : 'accessing' }
XSDateTime >> year: anInteger [

	year := anInteger
]

{ #category : 'private' }
XSDateTime >> yearAfter [
	"There is no year 0 in version 1.0 of the standard."

	^ year = -1
		  ifTrue: [ 1 ]
		  ifFalse: [ year + 1 ]
]
