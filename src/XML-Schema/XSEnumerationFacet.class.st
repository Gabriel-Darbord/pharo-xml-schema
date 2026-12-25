"
I am the facet enumeration. My value is an array of typed values, see XSSimpleValue. A value has to equal one of them.
"
Class {
	#name : 'XSEnumerationFacet',
	#superclass : 'XSFacet',
	#instVars : [
		'members'
	],
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSEnumerationFacet class >> facetName [

	^ 'enumeration'
]

{ #category : 'testing' }
XSEnumerationFacet >> accepts: aSimpleValue [

	^ members includes: aSimpleValue
]

{ #category : 'accessing' }
XSEnumerationFacet >> displayValue [
	"Show the first values only, since a list of countries is long."

	| shown |
	shown := ', ' join: ((value first: (10 min: value size)) collect: [ :each | each lexical ]).
	^ value size > 10
		  ifTrue: [ String streamContents: [ :stream | stream << shown << ' and ' << (value size - 10) printString << ' more' ] ]
		  ifFalse: [ shown ]
]

{ #category : 'explaining' }
XSEnumerationFacet >> reasonFor: aSimpleValue [

	^ String streamContents: [ :stream |
		  stream << 'The value ' << aSimpleValue lexical printString << ' is none of the values ' << self displayValue ]
]

{ #category : 'accessing' }
XSEnumerationFacet >> value: anArray [

	super value: anArray.
	members := anArray asSet
]
