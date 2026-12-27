"
I am the facet explicitTimezone of XML Schema 1.1. My value is required, prohibited or optional, and says whether a date or a time has a time zone.
"
Class {
	#name : 'XSExplicitTimezoneFacet',
	#superclass : 'XSFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSExplicitTimezoneFacet class >> facetName [

	^ 'explicitTimezone'
]

{ #category : 'testing' }
XSExplicitTimezoneFacet >> accepts: aSimpleValue [

	value = 'optional' ifTrue: [ ^ true ].
	^ aSimpleValue value hasTimeZone = (value = 'required')
]

{ #category : 'checking' }
XSExplicitTimezoneFacet >> checkAgainst: aFacet ifInvalid: aBlock [

	(aFacet value = 'optional' or: [ aFacet value = value ]) ifFalse: [
			aBlock value: self restrictionRule value: (String streamContents: [ :stream |
					 stream << 'The base type has the value ' << aFacet value << ', which does not allow ' << value ]) ]
]

{ #category : 'accessing' }
XSExplicitTimezoneFacet >> displayValue [

	^ value
]

{ #category : 'explaining' }
XSExplicitTimezoneFacet >> reasonFor: aSimpleValue [

	^ String streamContents: [ :stream |
			  stream << 'The value ' << aSimpleValue lexical printString << (value = 'required'
				   ifTrue: [ ' needs a time zone' ]
				   ifFalse: [ ' cannot have a time zone' ]) ]
]

{ #category : 'accessing' }
XSExplicitTimezoneFacet >> restrictionRule [

	^ 'timezone-valid-restriction'
]
