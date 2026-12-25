"
I am the facet fractionDigits: the greatest number of digits after the decimal point. Digits that do not change the number do not count.
"
Class {
	#name : 'XSFractionDigitsFacet',
	#superclass : 'XSDigitsFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSFractionDigitsFacet class >> facetName [

	^ 'fractionDigits'
]

{ #category : 'checking' }
XSFractionDigitsFacet >> checkWithOthersIn: aSimpleType ifInvalid: aBlock [

	(aSimpleType facetNamed: 'totalDigits') ifNotNil: [ :total |
		value > total value ifTrue: [ aBlock value: 'fractionDigits-totalDigits' value: 'fractionDigits is greater than totalDigits' ] ]
]

{ #category : 'private' }
XSFractionDigitsFacet >> digitsOf: aSimpleValue [

	^ aSimpleValue type primitive fractionDigitsOf: aSimpleValue value
]
