"
I am the facet totalDigits: the greatest number of digits of a decimal. Digits that do not change the number do not count.
"
Class {
	#name : 'XSTotalDigitsFacet',
	#superclass : 'XSDigitsFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSTotalDigitsFacet class >> facetName [

	^ 'totalDigits'
]

{ #category : 'private' }
XSTotalDigitsFacet >> digitsOf: aSimpleValue [

	^ aSimpleValue type primitive totalDigitsOf: aSimpleValue value
]
