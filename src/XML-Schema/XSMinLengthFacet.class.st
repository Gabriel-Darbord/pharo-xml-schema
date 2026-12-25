"
I am the facet minLength: the least size of a value.
"
Class {
	#name : 'XSMinLengthFacet',
	#superclass : 'XSSizeFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSMinLengthFacet class >> facetName [

	^ 'minLength'
]

{ #category : 'testing' }
XSMinLengthFacet >> acceptsSize: anInteger [

	^ anInteger >= value
]

{ #category : 'checking' }
XSMinLengthFacet >> checkAgainst: aFacet ifInvalid: aBlock [

	value < aFacet value ifTrue: [
			aBlock value: self restrictionRule value: (String streamContents: [ :stream |
					 stream << 'The value ' << value printString << ' is less than ' << aFacet value printString << ' in the base type' ]) ]
]

{ #category : 'checking' }
XSMinLengthFacet >> checkWithOthersIn: aSimpleType ifInvalid: aBlock [

	(aSimpleType facetNamed: 'maxLength') ifNotNil: [ :limit |
		value > limit value ifTrue: [
			aBlock value: 'minLength-less-than-equal-to-maxLength' value: 'minLength is greater than maxLength' ] ].
	(aSimpleType facets includesKey: 'length') ifTrue: [ ^ self ].
	(aSimpleType facetNamed: 'length') ifNotNil: [ :length | length checkIn: aSimpleType with: self name ifInvalid: aBlock ]
]
