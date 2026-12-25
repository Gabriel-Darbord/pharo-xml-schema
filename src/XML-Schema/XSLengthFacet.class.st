"
I am the facet length: the exact size of a value.
"
Class {
	#name : 'XSLengthFacet',
	#superclass : 'XSSizeFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSLengthFacet class >> facetName [

	^ 'length'
]

{ #category : 'testing' }
XSLengthFacet >> acceptsSize: anInteger [

	^ anInteger = value
]

{ #category : 'checking' }
XSLengthFacet >> checkAgainst: aFacet ifInvalid: aBlock [

	value = aFacet value ifFalse: [
			aBlock value: self restrictionRule value: (String streamContents: [ :stream |
					 stream << 'The length ' << value printString << ' is not the length ' << aFacet value printString << ' of the base type' ]) ]
]

{ #category : 'checking' }
XSLengthFacet >> checkIn: aSimpleType with: aName ifInvalid: aBlock [
	"The length can only stand next to a limit that a type further up has set, and that did not have a length itself."

	(aSimpleType facetNamed: aName) ifNotNil: [ :limit |
			((limit acceptsSize: value) and: [ limit isOlderThanLengthIn: aSimpleType ]) ifFalse: [
				aBlock value: 'length-minLength-maxLength' value: 'The facet length does not go together with the facet ' , aName ] ]
]

{ #category : 'checking' }
XSLengthFacet >> checkWithOthersIn: aSimpleType ifInvalid: aBlock [

	self checkIn: aSimpleType with: 'minLength' ifInvalid: aBlock.
	self checkIn: aSimpleType with: 'maxLength' ifInvalid: aBlock
]
