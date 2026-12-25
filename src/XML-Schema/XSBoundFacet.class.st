"
I am one of the four facets that give a limit to an ordered type. The standard counts a value that cannot be compared with the limit as one that breaks it.
"
Class {
	#name : 'XSBoundFacet',
	#superclass : 'XSFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'testing' }
XSBoundFacet >> accepts: aSimpleValue [

	^ (aSimpleValue compare: value) ifNil: [ false ] ifNotNil: [ :order | self acceptsOrder: order ]
]

{ #category : 'testing' }
XSBoundFacet >> acceptsOrder: anInteger [
	"Answer whether a value is allowed that compares to mine as anInteger says: -1, 0 or 1."

	self subclassResponsibility
]

{ #category : 'checking' }
XSBoundFacet >> checkIn: aSimpleType ifInvalid: aBlock [

	super checkIn: aSimpleType ifInvalid: aBlock.
	self forbiddenOrders pairsDo: [ :limitName :orders |
			(aSimpleType baseType facetNamed: limitName) ifNotNil: [ :limit |
					(orders includes: (value compare: limit value)) ifTrue: [
							aBlock value: self restrictionRule value: (String streamContents: [ :stream |
									 stream << 'The value ' << self displayValue << ' goes past ' << limitName << ' ' << limit displayValue
									 << ' of the base type' ]) ] ] ]
]

{ #category : 'checking' }
XSBoundFacet >> checkIn: aSimpleType with: aName forbidden: orders rule: aRule ifInvalid: aBlock [
	"Check me with another limit of the same derivation step."

	aSimpleType facets at: aName ifPresent: [ :limit |
			(orders includes: (value compare: limit value)) ifTrue: [
					aBlock value: aRule value: (String streamContents: [ :stream |
							 stream << self name << ' ' << self displayValue << ' does not go together with ' << aName << ' ' << limit displayValue ]) ] ]
]

{ #category : 'accessing' }
XSBoundFacet >> displayValue [

	^ value lexical
]

{ #category : 'accessing' }
XSBoundFacet >> forbiddenOrders [
	"Answer the names of the four limits, each with the orders that my value must not have to a limit of this name in the base type. This is the table of the standard."

	self subclassResponsibility
]

{ #category : 'explaining' }
XSBoundFacet >> reasonFor: aSimpleValue [

	^ String streamContents: [ :stream |
		  stream << 'The value ' << aSimpleValue lexical << ' is outside the limit: ' << self name << ' is ' << self displayValue ]
]
