"
I make a simple type with the rules of XML Schema 1.1.
"
Class {
	#name : 'XSSimpleTypeBuilder11',
	#superclass : 'XSSimpleTypeBuilder',
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'facets' }
XSSimpleTypeBuilder11 >> facetNamed: aString from: aCollection for: aType [
	"All assertions of one step are one facet."

	aString = 'assertion' ifFalse: [ ^ super facetNamed: aString from: aCollection for: aType ].
	^ XSAssertionFacet value: (builder assertionsFrom: aCollection)
]

{ #category : 'building' }
XSSimpleTypeBuilder11 >> unionOf: aCollection at: aNode [
	"A union in a union keeps its own facets, so it stays a member."

	aCollection do: [ :each |
			each isSpecial ifTrue: [
					builder
						problem: 'cos-st-restricts.3.1'
						reason: ('A union cannot have the member type {1}' format: { each name localName })
						node: aNode ].
			builder checkUseOf: each at: aNode ].
	^ XSUnionType11 of: aCollection under: builder builtInTypes anySimpleType
]
