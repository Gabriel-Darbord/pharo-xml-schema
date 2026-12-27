"
I make a simple type from an element simpleType, or from the facets in a simpleContent.
"
Class {
	#name : 'XSSimpleTypeBuilder',
	#superclass : 'XSTypeBuilder',
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'facets' }
XSSimpleTypeBuilder >> boundFrom: aNode for: aType [
	"Answer the value of a facet such as minInclusive. It has to be a value of the base type, or else its exclusive bound itself."

	| literal known builtIn value |
	literal := aNode literalAt: 'value'.
	^ aType typedValueFrom: literal in: aNode context ifInvalid: [ :rule :reason |
			  known := aType facetNamed: aNode localName.
			  builtIn := aType.
			  [ builtIn name isNotNil and: [ builtIn name namespace = XSName schemaNamespace ] ] whileFalse: [ builtIn := builtIn baseType ].
			  value := builtIn typedValueFrom: literal in: aNode context ifInvalid: [ :aRule :aReason | nil ].
			  ((aNode localName includesSubstring: 'Exclusive') and: [
				   value isNotNil and: [ known isNotNil and: [ known value value = value value ] ] ])
				  ifTrue: [ value ]
				  ifFalse: [
						  self
							  refuseValueFor: rule
							  reason: reason
							  as: aNode localName , '-valid-restriction'
							  node: aNode.
						  nil ] ]
]

{ #category : 'facets' }
XSSimpleTypeBuilder >> enumerationValueFrom: aNode for: aType [

	| value |
	value := aType typedValueFrom: (aNode literalAt: 'value') in: aNode context ifInvalid: [ :rule :reason |
			         self
				         refuseValueFor: rule
				         reason: reason
				         as: 'enumeration-valid-restriction'
				         node: aNode.
			         ^ nil ].
	value atomsDo: [ :each |
			(each type primitive name = 'NOTATION' and: [ (builder isNotation: each value) not ]) ifTrue: [
				builder problem: 'src-resolve.1' reason: ('There is no notation with the name {1}' format: { each value }) node: aNode ] ].
	^ value
]

{ #category : 'facets' }
XSSimpleTypeBuilder >> facetNamed: aString from: aCollection for: aType [

	| node value facet |
	node := aCollection first.
	aString = 'pattern' ifTrue: [
		^ XSPatternFacet value: (aCollection asArray collect: [ :each | self regexFrom: each ] thenReject: [ :each | each isNil ]) ].
	aString = 'enumeration' ifTrue: [
			^ XSEnumerationFacet value:
				  (aCollection asArray collect: [ :each | self enumerationValueFrom: each for: aType ] thenReject: [ :each | each isNil ]) ].
	aCollection size > 1 ifTrue: [
			builder
				problem: 'src-single-facet-value'
				reason: ('The facet {1} can stand only once' format: { aString })
				node: aCollection second ].
	(#( 'whiteSpace' 'explicitTimezone' ) includes: aString) ifTrue: [ value := node at: 'value' ].
	(#( 'length' 'minLength' 'maxLength' 'totalDigits' 'fractionDigits' ) includes: aString) ifTrue: [
		value := (node at: 'value') asInteger ].
	value ifNil: [ value := (self boundFrom: node for: aType) ifNil: [ ^ nil ] ].
	facet := (XSFacet named: aString) value: value.
	(node flagAt: 'fixed') ifTrue: [ facet beFixed ].
	^ facet
]

{ #category : 'facets' }
XSSimpleTypeBuilder >> facetsFrom: aCollection for: aType [
	"Answer the facets for a restriction of aType. All patterns of one step are one facet, and so are all enumerations."

	| byName |
	byName := OrderedDictionary new.
	aCollection do: [ :each | (byName at: each localName ifAbsentPut: [ OrderedCollection new ]) add: each ].
	^ Array streamContents: [ :stream |
			  byName keysAndValuesDo: [ :name :nodes |
				  (self facetNamed: name from: nodes for: aType) ifNotNil: [ :facet | stream nextPut: facet ] ] ]
]

{ #category : 'building' }
XSSimpleTypeBuilder >> listFrom: aNode [

	| item |
	item := self typeAt: 'itemType' of: aNode rule: 'src-simple-type.3'.
	(item isSpecial or: [ item holdsLists ]) ifTrue: [
			builder
				problem: 'cos-st-restricts.2.1'
				reason: ('The definition of {1} gives no atomic values for a list' format: { item label })
				node: aNode ].
	(item final includes: 'list') ifTrue: [
			builder
				problem: 'cos-st-restricts.2.3.1.1'
				reason: ('The definition of {1} forbids a list of it' format: { item label })
				node: aNode ].
	builder checkUseOf: item at: aNode.
	^ XSListType of: item under: builder builtInTypes anySimpleType
]

{ #category : 'facets' }
XSSimpleTypeBuilder >> refuseValueFor: aRule reason: aString as: anotherRule node: aNode [

	builder
		refuseValueFor: aRule
		reason: ((XSProblem isOpenRule: aRule)
				 ifTrue: [ aString ]
				 ifFalse: [ 'The value is none of the base type. ' , aString ])
		as: anotherRule
		node: aNode
]

{ #category : 'facets' }
XSSimpleTypeBuilder >> regexFrom: aNode [

	^ [ builder version regexClass on: (aNode literalAt: 'value') ]
		  on: XSInvalidRegex
		  do: [ :error |
				  builder problem: 'pattern-value' reason: error messageText node: aNode.
				  nil ]
]

{ #category : 'building' }
XSSimpleTypeBuilder >> restrict: aType at: aNode with: aCollection [
	"Answer the type that restricts aType with the facets that the elements of aCollection define. A facet that does not apply to aType is a problem, and it cannot check the values that the schema has. So the type does not keep it."

	| type facets |
	(aType final includes: 'restriction') ifTrue: [
		builder
			problem: 'st-props-correct.3'
			reason: ('The definition of {1} forbids a restriction' format: { aType label })
			node: aNode ].
	type := aType restriction.
	facets := self facetsFrom: aCollection for: aType.
	type facets: facets.
	type checkFacetsIfInvalid: [ :rule :reason | builder problem: rule reason: reason node: aNode ].
	type facets: (facets select: [ :each | aType facetNames includes: each name ]).
	^ type
]

{ #category : 'building' }
XSSimpleTypeBuilder >> restrictionFrom: aNode [
	"A base type that does not exist is a problem already, and gives no second one here."

	| base count |
	count := builder problems size.
	base := self typeAt: 'base' of: aNode rule: 'src-simple-type.2'.
	base isSpecial ifTrue: [
			count = builder problems size ifTrue: [
					builder
						problem: 'cos-st-restricts.1.1'
						reason: ('A restriction needs another base type than {1}' format: { base name localName })
						node: aNode ].
			base := builder builtInTypes string ].
	^ self restrict: base at: aNode with: (aNode contents reject: [ :each | each localName = 'simpleType' ])
]

{ #category : 'building' }
XSSimpleTypeBuilder >> typeAt: aString of: aNode rule: aRule [
	"Answer the type that the attribute aString names, or that the child simpleType defines. There has to be exactly one of them."

	| child |
	child := aNode childNamed: 'simpleType'.
	(aNode has: aString) = child isNotNil ifTrue: [
			builder
				problem: aRule
				reason: ('The element {1} needs either the attribute {2} or the child simpleType' format: {
							 aNode localName.
							 aString })
				node: aNode ].
	(aNode has: aString) ifTrue: [ ^ builder simpleTypeNamed: (aNode at: aString) at: aNode ].
	^ child ifNil: [ builder builtInTypes string ] ifNotNil: [ self typeFrom: child named: nil ]
]

{ #category : 'building' }
XSSimpleTypeBuilder >> typeFrom: aNode named: anXSName [
	"Answer the simple type that aNode, an element simpleType, defines."

	| child type |
	child := aNode contents first.
	type := child localName = 'restriction'
		        ifTrue: [ self restrictionFrom: child ]
		        ifFalse: [
				        child localName = 'list'
					        ifTrue: [ self listFrom: child ]
					        ifFalse: [ self unionFrom: child ] ].
	^ type
		  name: anXSName;
		  final: (builder
				   derivationsIn: (aNode at: 'final' ifAbsent: [ aNode document finalDefault ])
				   from: #( 'extension' 'restriction' 'list' 'union' ));
		  yourself
]

{ #category : 'building' }
XSSimpleTypeBuilder >> unionFrom: aNode [

	| members |
	members := ((aNode at: 'memberTypes' ifAbsent: [ '' ]) substrings collect: [ :each | builder simpleTypeNamed: each at: aNode ])
	           , ((aNode childrenNamed: 'simpleType') collect: [ :each | self typeFrom: each named: nil ]).
	members ifEmpty: [ builder problem: 'src-union-memberTypes-or-simpleTypes' reason: 'A union needs member types' node: aNode ].
	members do: [ :each |
			(each final includes: 'union') ifTrue: [
					builder
						problem: 'cos-st-restricts.3.3.1.1'
						reason: ('The definition of {1} forbids a union with it' format: { each label })
						node: aNode ] ].
	^ self unionOf: members at: aNode
]

{ #category : 'building' }
XSSimpleTypeBuilder >> unionOf: aCollection at: aNode [
	"The members of a union in a union are taken instead of it, as version 1.0 says."

	^ XSUnionType of: (aCollection flatCollect: [ :each | each memberTypes ] as: Array)
]
