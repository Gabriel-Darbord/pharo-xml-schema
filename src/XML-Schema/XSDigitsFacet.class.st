"
I am one of the facets totalDigits and fractionDigits. My value is a number of digits.
"
Class {
	#name : 'XSDigitsFacet',
	#superclass : 'XSFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'testing' }
XSDigitsFacet >> accepts: aSimpleValue [

	^ (self digitsOf: aSimpleValue) <= value
]

{ #category : 'checking' }
XSDigitsFacet >> checkAgainst: aFacet ifInvalid: aBlock [

	value > aFacet value ifTrue: [
			aBlock value: self restrictionRule value: (String streamContents: [ :stream |
					 stream << 'The value ' << value printString << ' is greater than ' << aFacet value printString << ' in the base type' ]) ]
]

{ #category : 'private' }
XSDigitsFacet >> digitsOf: aSimpleValue [

	self subclassResponsibility
]

{ #category : 'explaining' }
XSDigitsFacet >> reasonFor: aSimpleValue [

	^ String streamContents: [ :stream |
			  stream << 'The value ' << aSimpleValue lexical << ' needs ' << (self digitsOf: aSimpleValue) printString << ' digits, and '
			  << self name << ' is ' << self displayValue ]
]
