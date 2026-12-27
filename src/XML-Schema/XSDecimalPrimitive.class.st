"
I am the type decimal. My values are integers and scaled decimals, which are exact, whatever the number of digits is. A literal with a decimal point gives a scaled decimal that keeps its number of digits: 12.50 gives 12.50s2, which equals 12.5.
"
Class {
	#name : 'XSDecimalPrimitive',
	#superclass : 'XSPrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'values' }
XSDecimalPrimitive >> compare: aValue with: anotherValue [

	^ (aValue - anotherValue) sign
]

{ #category : 'accessing' }
XSDecimalPrimitive >> facetNames [

	^ #( 'totalDigits' 'fractionDigits' ) , self boundFacetNames
]

{ #category : 'expressions' }
XSDecimalPrimitive >> family [

	^ 'number'
]

{ #category : 'values' }
XSDecimalPrimitive >> fractionDigitsOf: aValue [
	"Answer the number of digits after the decimal point that aValue needs."

	| digits rest |
	digits := 0.
	rest := aValue asFraction.
	[ rest isInteger ] whileFalse: [
			rest := rest * 10.
			digits := digits + 1 ].
	^ digits
]

{ #category : 'expressions' }
XSDecimalPrimitive >> hasFiniteDecimals: aNumber [

	| rest |
	rest := aNumber asFraction denominator.
	#( 2 5 ) do: [ :factor | [ rest \\ factor = 0 ] whileTrue: [ rest := rest // factor ] ].
	^ rest = 1
]

{ #category : 'expressions' }
XSDecimalPrimitive >> hasOrder [

	^ true
]

{ #category : 'expressions' }
XSDecimalPrimitive >> hasTruth [

	^ true
]

{ #category : 'expressions' }
XSDecimalPrimitive >> isNumeric [

	^ true
]

{ #category : 'expressions' }
XSDecimalPrimitive >> isTrue: aValue [

	^ aValue isZero not
]

{ #category : 'expressions' }
XSDecimalPrimitive >> orderOf: aValue with: anotherValue [

	^ self compare: aValue with: anotherValue
]

{ #category : 'expressions' }
XSDecimalPrimitive >> rank [
	"An operation with two numbers takes the type with the greater rank."

	^ 1
]

{ #category : 'expressions' }
XSDecimalPrimitive >> rounded: aNumber [
	"Answer the value of mine nearest to an exact number. When its decimals do not end, 20 of them are kept."

	| scale |
	aNumber isInteger ifTrue: [ ^ aNumber ].
	scale := 10 raisedTo: 20.
	^ (self hasFiniteDecimals: aNumber)
		  ifTrue: [ aNumber ]
		  ifFalse: [ (aNumber * scale) rounded / scale ]
]

{ #category : 'expressions' }
XSDecimalPrimitive >> stringOf: aValue [
	"Without zeros at the end, and without a decimal point for an integer."

	| exact digits |
	exact := aValue asFraction.
	exact isInteger ifTrue: [ ^ exact printString ].
	digits := self fractionDigitsOf: exact.
	^ String streamContents: [ :stream |
			  exact < 0 ifTrue: [ stream nextPut: $- ].
			  stream
				  print: exact abs truncated;
				  nextPut: $.;
				  nextPutAll: ((exact abs fractionPart * (10 raisedTo: digits)) asInteger printPaddedWith: $0 to: digits) ]
]

{ #category : 'values' }
XSDecimalPrimitive >> totalDigitsOf: aValue [
	"Answer the least number of digits n so that aValue is an integer with at most n digits, divided by a power of ten that is at most n. So 0.05 needs two digits."

	| digits |
	digits := self fractionDigitsOf: aValue.
	^ (aValue * (10 raisedTo: digits)) truncated abs printString size max: digits
]

{ #category : 'reading' }
XSDecimalPrimitive >> valueFrom: aString in: aContext [

	| scanner sign whole decimals value |
	scanner := XSLexicalScanner on: aString.
	sign := 1.
	(scanner skip: $-)
		ifTrue: [ sign := -1 ]
		ifFalse: [ scanner skip: $+ ].
	whole := scanner digitRun.
	decimals := (scanner skip: $.)
		            ifTrue: [ scanner digitRun ]
		            ifFalse: [ '' ].
	(scanner atEnd and: [ whole isNotEmpty or: [ decimals isNotEmpty ] ]) ifFalse: [ ^ nil ].
	value := (whole , decimals) asInteger * sign.
	^ decimals
		  ifEmpty: [ value ]
		  ifNotEmpty: [ ScaledDecimal newFromNumber: value / (10 raisedTo: decimals size) scale: decimals size ]
]
