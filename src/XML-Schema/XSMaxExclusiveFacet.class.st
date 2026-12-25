"
I am the facet maxExclusive: every value is less than mine.
"
Class {
	#name : 'XSMaxExclusiveFacet',
	#superclass : 'XSBoundFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSMaxExclusiveFacet class >> facetName [

	^ 'maxExclusive'
]

{ #category : 'testing' }
XSMaxExclusiveFacet >> acceptsOrder: anInteger [

	^ anInteger < 0
]

{ #category : 'accessing' }
XSMaxExclusiveFacet >> forbiddenOrders [

	^ #( 'maxExclusive' #( 1 ) 'maxInclusive' #( 1 ) 'minInclusive' #( -1 0 ) 'minExclusive' #( -1 0 ) )
]
