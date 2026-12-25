"
I am the facet maxLength: the greatest size of a value.
"
Class {
	#name : 'XSMaxLengthFacet',
	#superclass : 'XSSizeFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSMaxLengthFacet class >> facetName [

	^ 'maxLength'
]

{ #category : 'testing' }
XSMaxLengthFacet >> acceptsSize: anInteger [

	^ anInteger <= value
]

{ #category : 'checking' }
XSMaxLengthFacet >> checkAgainst: aFacet ifInvalid: aBlock [

	value > aFacet value ifTrue: [
			aBlock value: self restrictionRule value: (String streamContents: [ :stream |
					 stream << 'The value ' << value printString << ' is greater than ' << aFacet value printString << ' in the base type' ]) ]
]

{ #category : 'checking' }
XSMaxLengthFacet >> checkWithOthersIn: aSimpleType ifInvalid: aBlock [
	"The facet minLength compares itself with me when it belongs to the same step."

	(aSimpleType facets includesKey: 'minLength') ifFalse: [
			(aSimpleType facetNamed: 'minLength') ifNotNil: [ :limit |
				limit value > value ifTrue: [
					aBlock value: 'minLength-less-than-equal-to-maxLength' value: 'minLength is greater than maxLength' ] ] ].
	(aSimpleType facets includesKey: 'length') ifTrue: [ ^ self ].
	(aSimpleType facetNamed: 'length') ifNotNil: [ :length | length checkIn: aSimpleType with: self name ifInvalid: aBlock ]
]
