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
