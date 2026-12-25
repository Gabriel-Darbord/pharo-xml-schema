"
I am one of the facets length, minLength and maxLength. My value is a number of characters, bytes or items, whichever the type counts.
"
Class {
	#name : 'XSSizeFacet',
	#superclass : 'XSFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'testing' }
XSSizeFacet >> accepts: aSimpleValue [

	^ aSimpleValue size ifNil: [ true ] ifNotNil: [ :size | self acceptsSize: size ]
]

{ #category : 'testing' }
XSSizeFacet >> acceptsSize: anInteger [

	self subclassResponsibility
]

{ #category : 'testing' }
XSSizeFacet >> isOlderThanLengthIn: aSimpleType [
	"Answer whether a type from which aSimpleType derives has the limit that I set, and no length."

	| type inherited |
	type := aSimpleType baseType.
	[ (inherited := type facetNamed: self name) isNotNil ] whileTrue: [
			(inherited value = value and: [ (type facetNamed: 'length') isNil ]) ifTrue: [ ^ true ].
			type := type baseType ].
	^ false
]

{ #category : 'explaining' }
XSSizeFacet >> reasonFor: aSimpleValue [

	^ String streamContents: [ :stream |
		  stream << 'The value has the length ' << aSimpleValue size printString << ', and ' << self name << ' is ' << self displayValue ]
]
