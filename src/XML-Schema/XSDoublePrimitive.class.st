"
I am the type double. My values are floats, rounded correctly from the decimal form. There is only one zero and one NaN, and NaN equals itself.
"
Class {
	#name : 'XSDoublePrimitive',
	#superclass : 'XSPrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'values' }
XSDoublePrimitive >> compare: aValue with: anotherValue [

	(aValue isNaN or: [ anotherValue isNaN ]) ifTrue: [ ^ (aValue isNaN and: [ anotherValue isNaN ]) ifTrue: [ 0 ] ].
	aValue = anotherValue ifTrue: [ ^ 0 ].
	^ aValue < anotherValue
		  ifTrue: [ -1 ]
		  ifFalse: [ 1 ]
]

{ #category : 'reading' }
XSDoublePrimitive >> exponentFrom: aScanner [
	"Answer 0 when there is no exponent, and nil when its number is missing."

	((aScanner skip: $e) or: [ aScanner skip: $E ]) ifFalse: [ ^ 0 ].
	^ (self signFrom: aScanner) in: [ :sign | aScanner unsignedInteger ifNotNil: [ :digits | digits * sign ] ]
]

{ #category : 'accessing' }
XSDoublePrimitive >> facetNames [

	^ self boundFacetNames
]

{ #category : 'expressions' }
XSDoublePrimitive >> family [

	^ 'number'
]

{ #category : 'reading' }
XSDoublePrimitive >> floatFrom: anInteger exponent: anExponent [
	"Answer the float nearest to anInteger times a power of ten. Numbers that are far outside the range are not computed, because their exponent can have any size."

	| magnitude |
	anInteger = 0 ifTrue: [ ^ 0.0 ].
	magnitude := anInteger numberOfDigits + anExponent.
	magnitude > 400 ifTrue: [ ^ Float infinity ].
	magnitude < -400 ifTrue: [ ^ 0.0 ].
	^ self round: anInteger * (10 raisedTo: anExponent)
]

{ #category : 'expressions' }
XSDoublePrimitive >> hasOrder [

	^ true
]

{ #category : 'expressions' }
XSDoublePrimitive >> hasTruth [

	^ true
]

{ #category : 'expressions' }
XSDoublePrimitive >> isNumeric [

	^ true
]

{ #category : 'expressions' }
XSDoublePrimitive >> isTrue: aValue [

	^ (aValue isNaN or: [ aValue isZero ]) not
]

{ #category : 'values' }
XSDoublePrimitive >> keyFor: aValue [

	^ aValue isNaN
		  ifTrue: [ #NaN ]
		  ifFalse: [ aValue ]
]

{ #category : 'expressions' }
XSDoublePrimitive >> orderOf: aValue with: anotherValue [

	(aValue isNaN or: [ anotherValue isNaN ]) ifTrue: [ ^ nil ].
	aValue = anotherValue ifTrue: [ ^ 0 ].
	^ aValue < anotherValue
		  ifTrue: [ -1 ]
		  ifFalse: [ 1 ]
]

{ #category : 'expressions' }
XSDoublePrimitive >> rank [

	^ 3
]

{ #category : 'reading' }
XSDoublePrimitive >> round: aNumber [
	"Answer the float nearest to an exact positive number."

	^ aNumber asFloat
]

{ #category : 'expressions' }
XSDoublePrimitive >> rounded: aNumber [
	"Answer the value of mine nearest to aNumber."

	aNumber isFloat ifTrue: [ ^ aNumber ].
	aNumber isZero ifTrue: [ ^ 0.0 ].
	^ (self round: aNumber abs) * aNumber sign
]

{ #category : 'expressions' }
XSDoublePrimitive >> shortestDigitsOf: aFloat [
	"Answer the digits and the exponent of the shortest decimal that stands for a positive aFloat. The first digit is before the point."

	| text mantissa exponent point digits |
	text := aFloat printString.
	exponent := text indexOf: $e.
	mantissa := exponent = 0
		            ifTrue: [ text ]
		            ifFalse: [ text first: exponent - 1 ].
	exponent := exponent = 0
		            ifTrue: [ 0 ]
		            ifFalse: [ (text allButFirst: exponent) asInteger ].
	point := mantissa indexOf: $. ifAbsent: [ mantissa size + 1 ].
	digits := mantissa copyWithout: $..
	exponent := exponent + point - 2.
	[ digits size > 1 and: [ digits first = $0 ] ] whileTrue: [
			digits := digits allButFirst.
			exponent := exponent - 1 ].
	[ digits size > 1 and: [ digits last = $0 ] ] whileTrue: [ digits := digits allButLast ].
	^ digits -> exponent
]

{ #category : 'reading' }
XSDoublePrimitive >> signFrom: aScanner [

	(aScanner skip: $-) ifTrue: [ ^ -1 ].
	aScanner skip: $+.
	^ 1
]

{ #category : 'expressions' }
XSDoublePrimitive >> stringOf: aValue [
	"Between a millionth and a million as a decimal, and else with an exponent."

	| digits magnitude |
	aValue isNaN ifTrue: [ ^ 'NaN' ].
	aValue isInfinite ifTrue: [
			^ aValue > 0
				  ifTrue: [ 'INF' ]
				  ifFalse: [ '-INF' ] ].
	aValue isZero ifTrue: [
			^ aValue signBit = 1
				  ifTrue: [ '-0' ]
				  ifFalse: [ '0' ] ].
	digits := self shortestDigitsOf: aValue abs.
	magnitude := aValue abs.
	(magnitude >= 1.0e-6 and: [ magnitude < 1.0e6 ]) ifTrue: [
			| exact |
			exact := digits key asInteger * (10 raisedTo: digits value - digits key size + 1).
			^ (XSPrimitive named: 'decimal') stringOf: (aValue < 0
					   ifTrue: [ exact negated ]
					   ifFalse: [ exact ]) ].
	^ String streamContents: [ :stream |
			  aValue < 0 ifTrue: [ stream nextPut: $- ].
			  stream
				  nextPut: digits key first;
				  nextPut: $.;
				  nextPutAll: (digits key allButFirst ifEmpty: [ '0' ]);
				  nextPut: $E;
				  print: digits value ]
]

{ #category : 'reading' }
XSDoublePrimitive >> valueFrom: aString in: aContext [

	| scanner sign whole decimals exponent |
	aString = 'INF' ifTrue: [ ^ Float infinity ].
	aString = '-INF' ifTrue: [ ^ Float negativeInfinity ].
	aString = 'NaN' ifTrue: [ ^ Float nan ].
	scanner := XSLexicalScanner on: aString.
	sign := self signFrom: scanner.
	whole := scanner digitRun.
	decimals := (scanner skip: $.)
		            ifTrue: [ scanner digitRun ]
		            ifFalse: [ '' ].
	(whole isEmpty and: [ decimals isEmpty ]) ifTrue: [ ^ nil ].
	exponent := self exponentFrom: scanner.
	(exponent isNotNil and: [ scanner atEnd ]) ifFalse: [ ^ nil ].
	^ (self floatFrom: (whole , decimals) asInteger exponent: exponent - decimals size) * sign
]
