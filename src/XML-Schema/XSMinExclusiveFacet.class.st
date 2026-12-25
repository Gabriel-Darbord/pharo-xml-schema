"
I am the facet minExclusive: every value is greater than mine.
"
Class {
	#name : 'XSMinExclusiveFacet',
	#superclass : 'XSBoundFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSMinExclusiveFacet class >> facetName [

	^ 'minExclusive'
]

{ #category : 'testing' }
XSMinExclusiveFacet >> acceptsOrder: anInteger [

	^ anInteger > 0
]

{ #category : 'checking' }
XSMinExclusiveFacet >> checkWithOthersIn: aSimpleType ifInvalid: aBlock [

	self
		checkIn: aSimpleType
		with: 'maxExclusive'
		forbidden: #( 1 )
		rule: 'minExclusive-less-than-equal-to-maxExclusive'
		ifInvalid: aBlock.
	self
		checkIn: aSimpleType
		with: 'maxInclusive'
		forbidden: #( 0 1 )
		rule: 'minExclusive-less-than-maxInclusive'
		ifInvalid: aBlock
]

{ #category : 'accessing' }
XSMinExclusiveFacet >> forbiddenOrders [

	^ #( 'minExclusive' #( -1 ) 'maxInclusive' #( 1 ) 'minInclusive' #( -1 ) 'maxExclusive' #( 0 1 ) )
]
