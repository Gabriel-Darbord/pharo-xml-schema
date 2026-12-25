"
I am the facet whiteSpace. My value is preserve, replace or collapse. I change a string before a type reads it.

	XSWhiteSpaceFacet collapse normalize: '  a   b '. ""a b""
"
Class {
	#name : 'XSWhiteSpaceFacet',
	#superclass : 'XSFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'instance creation' }
XSWhiteSpaceFacet class >> collapse [

	^ self value: 'collapse'
]

{ #category : 'accessing' }
XSWhiteSpaceFacet class >> facetName [

	^ 'whiteSpace'
]

{ #category : 'instance creation' }
XSWhiteSpaceFacet class >> preserve [

	^ self value: 'preserve'
]

{ #category : 'instance creation' }
XSWhiteSpaceFacet class >> replace [

	^ self value: 'replace'
]

{ #category : 'testing' }
XSWhiteSpaceFacet >> accepts: aSimpleValue [

	^ true
]

{ #category : 'checking' }
XSWhiteSpaceFacet >> checkAgainst: aFacet ifInvalid: aBlock [

	self strength < aFacet strength ifTrue: [
			aBlock value: self restrictionRule value: (String streamContents: [ :stream |
					 stream << 'The base type has the value ' << aFacet value << ', which keeps less white space than ' << value ]) ]
]

{ #category : 'normalizing' }
XSWhiteSpaceFacet >> collapse: aString [

	| wasSpace |
	wasSpace := true.
	aString do: [ :each |
			| isSpace |
			isSpace := each asInteger <= 32.
			(isSpace and: [ wasSpace or: [ each ~~ Character space ] ]) ifTrue: [ ^ self rebuildCollapsed: aString ].
			wasSpace := isSpace ].
	^ (wasSpace and: [ aString isNotEmpty ])
		  ifTrue: [ self rebuildCollapsed: aString ]
		  ifFalse: [ aString ]
]

{ #category : 'accessing' }
XSWhiteSpaceFacet >> displayValue [

	^ value asString
]

{ #category : 'normalizing' }
XSWhiteSpaceFacet >> normalize: aString [
	"Answer aString as my type reads it. The same string comes back when nothing has to change."

	value = 'preserve' ifTrue: [ ^ aString ].
	value = 'replace' ifTrue: [ ^ self replaceIn: aString ].
	^ self collapse: aString
]

{ #category : 'explaining' }
XSWhiteSpaceFacet >> reasonFor: aSimpleValue [
	"I change values and accept each of them."

	^ self shouldNotImplement
]

{ #category : 'normalizing' }
XSWhiteSpaceFacet >> rebuildCollapsed: aString [

	^ String new: aString size streamContents: [ :stream |
			  | pending |
			  pending := false.
			  aString do: [ :each |
					  each asInteger <= 32
						  ifTrue: [ pending := stream position > 0 ]
						  ifFalse: [
								  pending ifTrue: [ stream space ].
								  pending := false.
								  stream nextPut: each ] ] ]
]

{ #category : 'normalizing' }
XSWhiteSpaceFacet >> replaceIn: aString [

	(aString anySatisfy: [ :each | each asInteger < 32 ]) ifFalse: [ ^ aString ].
	^ aString collect: [ :each |
			  each asInteger < 32
				  ifTrue: [ Character space ]
				  ifFalse: [ each ] ]
]

{ #category : 'accessing' }
XSWhiteSpaceFacet >> strength [

	^ #( 'preserve' 'replace' 'collapse' ) indexOf: value
]
