"
I am the type duration. See XSDuration.
"
Class {
	#name : 'XSDurationPrimitive',
	#superclass : 'XSPrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'values' }
XSDurationPrimitive >> compare: aValue with: anotherValue [

	^ aValue compare: anotherValue
]

{ #category : 'accessing' }
XSDurationPrimitive >> facetNames [

	^ self boundFacetNames
]

{ #category : 'expressions' }
XSDurationPrimitive >> orderOf: aValue with: anotherValue [
	"Only durations of the same unit have an order, which the operators check. The other ones can be equal."

	aValue = anotherValue ifTrue: [ ^ 0 ].
	aValue months = anotherValue months ifTrue: [ ^ (aValue seconds - anotherValue seconds) sign ].
	aValue seconds = anotherValue seconds ifTrue: [ ^ (aValue months - anotherValue months) sign ].
	^ 1
]

{ #category : 'reading' }
XSDurationPrimitive >> readUnits: anArray from: aScanner [

	^ self readUnits: anArray from: aScanner orStopAt: #( $D )
]

{ #category : 'reading' }
XSDurationPrimitive >> readUnits: anArray from: aScanner orStopAt: aCollection [
	"Read numbers that are followed by the letters of anArray, which gives the weight of each. Answer the sum, or nil for a wrong number. Leave a number for the caller when one of aCollection follows it."

	| sum |
	sum := 0.
	anArray pairsDo: [ :letter :weight |
			aScanner isAtDigit ifTrue: [
					| number follower |
					follower := aScanner peekAfterDigits.
					follower = letter ifTrue: [
							number := aScanner unsignedInteger.
							aScanner skip: letter.
							sum := number * weight + sum ] ] ].
	(aScanner isAtDigit and: [ (aCollection includes: aScanner peekAfterDigits) not ]) ifTrue: [ ^ nil ].
	^ sum
]

{ #category : 'reading' }
XSDurationPrimitive >> timeFrom: aScanner [
	"Answer the seconds of the part after the letter T. Answer 0 when there is no such part, and nil when it is wrong or empty."

	| result whole fraction |
	(aScanner skip: $T) ifFalse: [ ^ 0 ].
	aScanner atEnd ifTrue: [ ^ nil ].
	result := self readUnits: #( $H 3600 $M 60 ) from: aScanner orStopAt: #( $. $S ).
	result ifNil: [ ^ nil ].
	aScanner atEnd ifTrue: [ ^ result ].
	whole := aScanner unsignedInteger.
	fraction := aScanner fraction.
	(whole isNotNil and: [ fraction isNotNil and: [ aScanner skip: $S ] ]) ifFalse: [ ^ nil ].
	^ result + whole + fraction
]

{ #category : 'reading' }
XSDurationPrimitive >> valueFrom: aString in: aContext [

	| scanner sign months days seconds |
	scanner := XSLexicalScanner on: aString.
	sign := (scanner skip: $-)
		        ifTrue: [ -1 ]
		        ifFalse: [ 1 ].
	(scanner skip: $P) ifFalse: [ ^ nil ].
	scanner atEnd ifTrue: [ ^ nil ].
	months := self readUnits: #( $Y 12 $M 1 ) from: scanner.
	days := self readUnits: #( $D 86400 ) from: scanner.
	seconds := self timeFrom: scanner.
	(months isNotNil and: [ days isNotNil and: [ seconds isNotNil and: [ scanner atEnd ] ] ]) ifFalse: [ ^ nil ].
	^ XSDuration months: months * sign seconds: days + seconds * sign
]
