"
I am the type float. My values are floats that a number with 32 bits can hold. A literal is rounded once, from its exact value.
"
Class {
	#name : 'XSFloatPrimitive',
	#superclass : 'XSDoublePrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'expressions' }
XSFloatPrimitive >> rank [

	^ 2
]

{ #category : 'reading' }
XSFloatPrimitive >> round: aNumber [
	"Round once, to 24 bits, or to fewer when the number is so small that its last bit has the value 2 to the -149. A number half way between two floats goes to the even one."

	| exponent scaled mantissa rest |
	exponent := aNumber numerator highBit - aNumber denominator highBit - 24.
	aNumber >= (2 raisedTo: exponent + 24) ifTrue: [ exponent := exponent + 1 ].
	exponent := exponent max: -149.
	scaled := aNumber / (2 raisedTo: exponent).
	mantissa := scaled floor.
	rest := scaled - mantissa.
	(rest > (1 / 2) or: [ rest = (1 / 2) and: [ mantissa odd ] ]) ifTrue: [ mantissa := mantissa + 1 ].
	mantissa highBit + exponent > 128 ifTrue: [ ^ Float infinity ].
	^ mantissa asFloat timesTwoPower: exponent
]

{ #category : 'expressions' }
XSFloatPrimitive >> rounded: aNumber [

	(aNumber isFloat and: [ aNumber isNaN or: [ aNumber isInfinite or: [ aNumber isZero ] ] ]) ifTrue: [ ^ aNumber ].
	aNumber isZero ifTrue: [ ^ 0.0 ].
	^ (self round: aNumber abs asFraction) * aNumber sign
]

{ #category : 'expressions' }
XSFloatPrimitive >> shortestDigitsOf: aFloat [
	"The shortest decimal that a float of 24 bits comes back from."

	| exact |
	exact := aFloat asTrueFraction.
	1 to: 9 do: [ :count |
			| exponent scale digits |
			exponent := (aFloat log: 10) floor.
			[ exact >= (10 raisedTo: exponent + 1) ] whileTrue: [ exponent := exponent + 1 ].
			[ exact < (10 raisedTo: exponent) ] whileTrue: [ exponent := exponent - 1 ].
			scale := 10 raisedTo: exponent - count + 1.
			digits := (exact / scale) rounded.
			(self round: digits * scale) = aFloat ifTrue: [
					digits = (10 raisedTo: count) ifTrue: [ ^ '1' -> (exponent + 1) ].
					digits := digits printString.
					[ digits size > 1 and: [ digits last = $0 ] ] whileTrue: [ digits := digits allButLast ].
					^ digits -> exponent ] ].
	^ super shortestDigitsOf: aFloat
]
