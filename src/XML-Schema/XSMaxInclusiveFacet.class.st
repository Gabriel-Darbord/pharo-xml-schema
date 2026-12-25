"
I am the facet maxInclusive: the greatest value.
"
Class {
	#name : 'XSMaxInclusiveFacet',
	#superclass : 'XSBoundFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSMaxInclusiveFacet class >> facetName [

	^ 'maxInclusive'
]

{ #category : 'testing' }
XSMaxInclusiveFacet >> acceptsOrder: anInteger [

	^ anInteger <= 0
]

{ #category : 'checking' }
XSMaxInclusiveFacet >> checkWithOthersIn: aSimpleType ifInvalid: aBlock [

	(aSimpleType facets includesKey: 'maxExclusive') ifTrue: [
		aBlock value: 'maxInclusive-maxExclusive' value: 'A type cannot set both maxInclusive and maxExclusive' ]
]

{ #category : 'accessing' }
XSMaxInclusiveFacet >> forbiddenOrders [

	^ #( 'maxInclusive' #( 1 ) 'maxExclusive' #( 0 1 ) 'minInclusive' #( -1 ) 'minExclusive' #( -1 0 ) )
]
