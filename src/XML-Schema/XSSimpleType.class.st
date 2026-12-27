"
I am a simple type: I turn a string into a value, or say which rule the string breaks.

	XSBuiltInTypes integer valueOf: ' 42 '. ""42""
	XSBuiltInTypes integer accepts: '4.2'. ""false""

My subclasses are the three varieties of the standard, and the type anySimpleType. My facets are those that my own step of derivation adds. The facets of the types I derive from count as well.
"
Class {
	#name : 'XSSimpleType',
	#superclass : 'XSType',
	#instVars : [
		'facets',
		'whiteSpace',
		'patterns',
		'valueFacets',
		'assertions'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'testing' }
XSSimpleType >> accepts: aString [

	self typedValueFrom: aString in: nil ifInvalid: [ :rule :reason | ^ false ].
	^ true
]

{ #category : 'accessing' }
XSSimpleType >> assertionFacets [
	"The assertions of all steps, the first step first. A value has to satisfy each of them."

	^ assertions
]

{ #category : 'accessing' }
XSSimpleType >> attributeUses [
	"I have no attributes."

	^ OrderedDictionary new
]

{ #category : 'accessing' }
XSSimpleType >> attributeWildcard [

	^ nil
]

{ #category : 'accessing' }
XSSimpleType >> block [
	"A simple type forbids nothing in a document."

	^ #(  )
]

{ #category : 'checking' }
XSSimpleType >> checkFacetsIfInvalid: aBlock [
	"Check my own facets with each other and with those of my base type. Evaluate aBlock with the rule and the reason for each rule that is broken."

	facets do: [ :each |
			(baseType facetNames includes: each name)
				ifTrue: [ each checkIn: self ifInvalid: aBlock ]
				ifFalse: [
						aBlock
							value: 'cos-applicable-facets'
							value:
							(String streamContents: [ :stream | stream << 'The facet ' << each name << ' does not apply to ' << baseType label ]) ] ]
]

{ #category : 'reading' }
XSSimpleType >> checkFacetsOf: aSimpleValue ifInvalid: aBlock [
	"Answer aSimpleValue when all facets accept it, my own ones and those of the types I derive from."

	patterns do: [ :each | (each accepts: aSimpleValue) ifFalse: [ ^ aBlock value: each rule value: (each reasonFor: aSimpleValue) ] ].
	valueFacets do: [ :each |
		(each accepts: aSimpleValue) ifFalse: [ ^ aBlock value: each rule value: (each reasonFor: aSimpleValue) ] ].
	assertions do: [ :each | each check: aSimpleValue ifInvalid: [ :rule :reason | ^ aBlock value: rule value: reason ] ].
	^ aSimpleValue
]

{ #category : 'private' }
XSSimpleType >> copyForRestriction [

	^ self copy
]

{ #category : 'accessing' }
XSSimpleType >> derivation [

	^ ((self isList or: [ self isUnion ]) and: [ self baseType isAnySimpleType ])
		  ifTrue: [ self variety ]
		  ifFalse: [ 'restriction' ]
]

{ #category : 'accessing' }
XSSimpleType >> facetNamed: aString [
	"Answer the facet that counts for me: my own one, or the one of the nearest type that I derive from. Answer nil when there is none."

	^ facets at: aString ifAbsent: [ baseType ifNotNil: [ baseType facetNamed: aString ] ]
]

{ #category : 'accessing' }
XSSimpleType >> facetNames [
	"Answer the names of the facets that a restriction of me can have."

	self subclassResponsibility
]

{ #category : 'accessing' }
XSSimpleType >> facets [
	"The facets of my own step of derivation by their names."

	^ facets
]

{ #category : 'accessing' }
XSSimpleType >> facets: aCollection [
	"Take the facets of aCollection for my own step. My base type has to be set before."

	facets := Dictionary new.
	aCollection do: [ :each | facets at: each name put: each ].
	self updateCaches
]

{ #category : 'testing' }
XSSimpleType >> hasID [
	"Answer whether a value of mine can be an ID."

	^ self identityKind = 'ID'
]

{ #category : 'accessing' }
XSSimpleType >> hasNoFacets [
	"Answer whether every value of my variety is allowed, also in the types from which I derive."

	^ patterns isEmpty and: [ valueFacets isEmpty and: [ assertions isEmpty ] ]
]

{ #category : 'testing' }
XSSimpleType >> holdsLists [
	"Answer whether a value of mine can be a list."

	^ self isList
]

{ #category : 'accessing' }
XSSimpleType >> identityKind [
	"One of ID, IDREF and ENTITY when my values have a meaning for the whole document, and nil otherwise."

	^ nil
]

{ #category : 'initialization' }
XSSimpleType >> initialize [

	super initialize.
	facets := Dictionary new
]

{ #category : 'testing' }
XSSimpleType >> isAbstract [

	^ false
]

{ #category : 'testing' }
XSSimpleType >> isAnyAtomicType [
	"Answer whether I am the type from which all primitive types derive in version 1.1."

	^ false
]

{ #category : 'testing' }
XSSimpleType >> isAnySimpleType [

	^ false
]

{ #category : 'testing' }
XSSimpleType >> isAtomic [

	^ false
]

{ #category : 'testing' }
XSSimpleType >> isDerivedFromID [

	^ self hasID
]

{ #category : 'testing' }
XSSimpleType >> isList [

	^ false
]

{ #category : 'testing' }
XSSimpleType >> isSimpleType [

	^ true
]

{ #category : 'testing' }
XSSimpleType >> isSpecial [
	"Answer whether I am one of the types that hold the values of all others, such as anySimpleType. No type can be made from them."

	^ self isAnySimpleType or: [ self isAnyAtomicType ]
]

{ #category : 'testing' }
XSSimpleType >> isUnion [

	^ false
]

{ #category : 'testing' }
XSSimpleType >> isUnionType [

	^ self isUnion
]

{ #category : 'accessing' }
XSSimpleType >> memberTypes [
	"The types whose values I have. Only a union has other ones than itself."

	^ { self }
]

{ #category : 'testing' }
XSSimpleType >> needsEnumeration [
	"Answer whether nothing can use me before a restriction lists my values. This is so for NOTATION."

	^ false
]

{ #category : 'reading' }
XSSimpleType >> normalize: aString [

	^ whiteSpace normalize: aString
]

{ #category : 'accessing' }
XSSimpleType >> patterns [
	"The pattern facets of all steps. A literal has to match each of them."

	^ patterns
]

{ #category : 'accessing' }
XSSimpleType >> primitive [
	"The primitive type my values belong to. It is nil when the values can come from several ones."

	self subclassResponsibility
]

{ #category : 'deriving' }
XSSimpleType >> restrictedWith: aCollection [
	"Answer a type that derives from me by the facets of aCollection. Signal XSInvalidValue with the first rule that they break."

	| type |
	type := self restriction facets: aCollection.
	type checkFacetsIfInvalid: [ :rule :reason | XSInvalidValue signalRule: rule because: reason ].
	^ type
]

{ #category : 'deriving' }
XSSimpleType >> restriction [
	"Answer a new type of my variety that derives from me, still without facets of its own."

	| type |
	type := self copyForRestriction.
	type
		name: nil;
		final: #(  );
		baseType: self;
		facets: #(  ).
	^ type
]

{ #category : 'accessing' }
XSSimpleType >> simpleContent [

	^ self
]

{ #category : 'accessing' }
XSSimpleType >> typedValueFrom: aString [
	"Answer the value of a literal together with its type, see XSSimpleValue. Signal XSInvalidValue when it is none of mine."

	^ self typedValueFrom: aString in: nil
]

{ #category : 'accessing' }
XSSimpleType >> typedValueFrom: aString in: aContext [
	"Read a literal where aContext tells the namespaces of prefixes, see XSNamespaceContext."

	^ self typedValueFrom: aString in: aContext ifInvalid: [ :rule :reason | XSInvalidValue signalRule: rule because: reason ]
]

{ #category : 'reading' }
XSSimpleType >> typedValueFrom: aString in: aContext ifInvalid: aBlock [
	"Answer the typed value of aString. When it is none of mine, answer the value of aBlock, which gets the name of the rule that is broken and a sentence that explains it."

	self subclassResponsibility
]

{ #category : 'private' }
XSSimpleType >> updateCaches [
	"Collect the facets that count for me. The size comes before the enumeration, since it explains more. The assertions come last, since they need the most work."

	whiteSpace := self facetNamed: 'whiteSpace'.
	patterns := baseType ifNil: [ #(  ) ] ifNotNil: [ baseType patterns ].
	facets at: 'pattern' ifPresent: [ :own | patterns := patterns copyWith: own ].
	valueFacets := #( 'length' 'minLength' 'maxLength' 'totalDigits' 'fractionDigits' 'minInclusive' 'minExclusive' 'maxInclusive'
	                  'maxExclusive' 'explicitTimezone' 'enumeration' )
		               collect: [ :each | self facetNamed: each ]
		               thenReject: [ :each | each isNil ].
	assertions := baseType ifNil: [ #(  ) ] ifNotNil: [ baseType assertionFacets ].
	facets at: 'assertion' ifPresent: [ :own | assertions := assertions copyWith: own ]
]

{ #category : 'accessing' }
XSSimpleType >> valueOf: aString [
	"Answer the value of a literal. Signal XSInvalidValue when it is none of mine."

	^ (self typedValueFrom: aString) value
]

{ #category : 'accessing' }
XSSimpleType >> variety [
	"One of atomic, list and union, and absent for anySimpleType."

	self subclassResponsibility
]

{ #category : 'accessing' }
XSSimpleType >> whiteSpace [

	^ whiteSpace
]
