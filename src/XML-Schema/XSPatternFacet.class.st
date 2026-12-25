"
I am the facet pattern. My value is an array of regular expressions, see XSRegex. A literal has to match one of them. The patterns of the base type count as well, since each type has its own facet.
"
Class {
	#name : 'XSPatternFacet',
	#superclass : 'XSFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSPatternFacet class >> facetName [

	^ 'pattern'
]

{ #category : 'testing' }
XSPatternFacet >> accepts: aSimpleValue [

	^ self acceptsLiteral: aSimpleValue lexical
]

{ #category : 'testing' }
XSPatternFacet >> acceptsLiteral: aString [

	^ value anySatisfy: [ :regex | regex matches: aString ]
]

{ #category : 'accessing' }
XSPatternFacet >> displayValue [

	^ ' or ' join: (value collect: [ :regex | regex pattern ])
]

{ #category : 'explaining' }
XSPatternFacet >> reasonFor: aSimpleValue [

	^ String streamContents: [ :stream |
		  stream << 'The value ' << aSimpleValue lexical printString << ' does not match the pattern ' << self displayValue ]
]
