"
I am the facet minInclusive: the least value.
"
Class {
	#name : 'XSMinInclusiveFacet',
	#superclass : 'XSBoundFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSMinInclusiveFacet class >> facetName [

	^ 'minInclusive'
]

{ #category : 'testing' }
XSMinInclusiveFacet >> acceptsOrder: anInteger [

	^ anInteger >= 0
]

{ #category : 'checking' }
XSMinInclusiveFacet >> checkWithOthersIn: aSimpleType ifInvalid: aBlock [

	self
		checkIn: aSimpleType
		with: 'maxInclusive'
		forbidden: #( 1 )
		rule: 'minInclusive-less-than-equal-to-maxInclusive'
		ifInvalid: aBlock.
	self
		checkIn: aSimpleType
		with: 'maxExclusive'
		forbidden: #( 0 1 )
		rule: 'minInclusive-less-than-maxExclusive'
		ifInvalid: aBlock.
	(aSimpleType facets includesKey: 'minExclusive') ifTrue: [
		aBlock value: 'minInclusive-minExclusive' value: 'A type cannot set both minInclusive and minExclusive' ]
]

{ #category : 'accessing' }
XSMinInclusiveFacet >> forbiddenOrders [

	^ #( 'minInclusive' #( -1 ) 'maxInclusive' #( 1 ) 'minExclusive' #( -1 0 ) 'maxExclusive' #( 0 1 ) )
]
