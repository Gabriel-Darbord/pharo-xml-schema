"
I am one of the types dateTime, time, date, gYearMonth, gYear, gMonthDay, gDay and gMonth. My template says which fields the literal has: Y for a year, M for a month, D for a day, t for a time. Every other character stands for itself. A time zone can follow.

See XSDateTime for the values.
"
Class {
	#name : 'XSDateTimePrimitive',
	#superclass : 'XSPrimitive',
	#instVars : [
		'template'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'private' }
XSDateTimePrimitive class >> name: aString template: anotherString [

	^ (self name: aString) setTemplate: anotherString
]

{ #category : 'values' }
XSDateTimePrimitive >> compare: aValue with: anotherValue [

	^ aValue compare: anotherValue
]

{ #category : 'accessing' }
XSDateTimePrimitive >> facetNames [

	^ self boundFacetNames copyWith: 'explicitTimezone'
]

{ #category : 'expressions' }
XSDateTimePrimitive >> hasOrder [
	"The parts of a date alone, such as a month, can only be equal."

	^ #( 'dateTime' 'date' 'time' ) includes: name
]

{ #category : 'expressions' }
XSDateTimePrimitive >> orderOf: aValue with: anotherValue [
	"A value without a time zone is one in UTC, the time zone that expressions take here."

	^ (aValue secondsOnTimeline - anotherValue secondsOnTimeline) sign
]

{ #category : 'reading' }
XSDateTimePrimitive >> read: aCharacter from: aScanner into: aDateTime [
	"Read the part of the template that aCharacter stands for. Answer whether it was there."

	aCharacter = $Y ifTrue: [
			^ (self yearFrom: aScanner) ifNil: [ false ] ifNotNil: [ :year |
					  aDateTime year: year.
					  true ] ].
	aCharacter = $M ifTrue: [
			^ (aScanner digits: 2) ifNil: [ false ] ifNotNil: [ :month |
					  aDateTime month: month.
					  true ] ].
	aCharacter = $D ifTrue: [
			^ (aScanner digits: 2) ifNil: [ false ] ifNotNil: [ :day |
					  aDateTime day: day.
					  true ] ].
	aCharacter = $t ifTrue: [ ^ self readTimeFrom: aScanner into: aDateTime ].
	^ aScanner skip: aCharacter
]

{ #category : 'reading' }
XSDateTimePrimitive >> readTimeFrom: aScanner into: aDateTime [
	"The hour 24 is allowed at midnight only."

	| hour minute second fraction |
	hour := aScanner digits: 2.
	(hour isNotNil and: [ aScanner skip: $: ]) ifFalse: [ ^ false ].
	minute := aScanner digits: 2.
	(minute isNotNil and: [ aScanner skip: $: ]) ifFalse: [ ^ false ].
	second := aScanner digits: 2.
	fraction := aScanner fraction.
	(second isNotNil and: [ fraction isNotNil ]) ifFalse: [ ^ false ].
	(hour <= 24 and: [ minute < 60 and: [ second < 60 ] ]) ifFalse: [ ^ false ].
	(hour = 24 and: [ minute + second + fraction > 0 ]) ifTrue: [ ^ false ].
	aDateTime hour: hour minute: minute second: second + fraction.
	^ true
]

{ #category : 'initialization' }
XSDateTimePrimitive >> setTemplate: aString [

	template := aString
]

{ #category : 'private' }
XSDateTimePrimitive >> template [

	^ template
]

{ #category : 'private' }
XSDateTimePrimitive >> valueClass [

	^ XSDateTime
]

{ #category : 'reading' }
XSDateTimePrimitive >> valueFrom: aString in: aContext [

	| scanner result |
	scanner := XSLexicalScanner on: aString.
	result := self valueClass template: template.
	template do: [ :each | (self read: each from: scanner into: result) ifFalse: [ ^ nil ] ].
	result hasPossibleDay ifFalse: [ ^ nil ].
	scanner atEnd ifFalse: [
			(scanner timeZone ifNil: [ ^ nil ]) in: [ :offset | result offset: offset ].
			scanner atEnd ifFalse: [ ^ nil ] ].
	^ self withHourBelow24: result
]

{ #category : 'reading' }
XSDateTimePrimitive >> withHourBelow24: aDateTime [
	"The hour 24 is the first moment of the following day. A time alone has no day, so there it is the hour 0."

	aDateTime hour = 24 ifFalse: [ ^ aDateTime ].
	aDateTime hour: 0 minute: 0 second: 0.
	aDateTime day ifNotNil: [ aDateTime nextDay ].
	^ aDateTime
]

{ #category : 'private' }
XSDateTimePrimitive >> yearFrom: aScanner [

	^ aScanner year
]
