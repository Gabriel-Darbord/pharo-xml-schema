"
I know the simple types that the second part of the standard defines, by their names.

	XSBuiltInTypes named: 'unsignedByte'
	XSBuiltInTypes decimal valueOf: '12.50'. ""12.50s2""
"
Class {
	#name : 'XSBuiltInTypes',
	#superclass : 'Object',
	#classInstVars : [
		'types',
		'anyType'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'private' }
XSBuiltInTypes class >> addDerivedTypesTo: aDictionary [

	self addStringTypesTo: aDictionary.
	self addNumberTypesTo: aDictionary.
	self addListTypesTo: aDictionary
]

{ #category : 'private' }
XSBuiltInTypes class >> addListTypesTo: aDictionary [
	"The class XSListType asks me for anySimpleType, so set the base type here."

	#( 'NMTOKENS' 'NMTOKEN' 'IDREFS' 'IDREF' 'ENTITIES' 'ENTITY' ) pairsDo: [ :listName :itemName |
			aDictionary at: listName put: (XSListType new
					 itemType: (aDictionary at: itemName);
					 name: (XSName schema: listName);
					 baseType: (aDictionary at: 'anySimpleType');
					 facets: {
							 XSWhiteSpaceFacet collapse beFixed.
							 (XSMinLengthFacet value: 1) };
					 yourself) ]
]

{ #category : 'private' }
XSBuiltInTypes class >> addNumberTypesTo: aDictionary [

	| digits |
	digits := (XSFractionDigitsFacet value: 0) beFixed.
	self
		derive: 'integer'
		from: 'decimal'
		in: aDictionary
		with: {
				digits.
				(XSPatternFacet value: { (self regexOn: '[\-+]?[0-9]+') }) }.
	self integerRanges do: [ :each |
			| base |
			base := aDictionary at: each second.
			self
				derive: each first
				from: each second
				in: aDictionary
				with: (Array streamContents: [ :stream |
							 each third ifNotNil: [ :least | stream nextPut: (XSMinInclusiveFacet value: (base typedValueFrom: least printString)) ].
							 each fourth ifNotNil: [ :most | stream nextPut: (XSMaxInclusiveFacet value: (base typedValueFrom: most printString)) ] ]) ]
]

{ #category : 'private' }
XSBuiltInTypes class >> addPrimitiveTypesTo: aDictionary under: aSimpleType [

	self primitives do: [ :each |
			aDictionary at: each name put: (XSAtomicType new
					 primitive: each;
					 name: (XSName schema: each name);
					 baseType: aSimpleType;
					 facets: { (each name = 'string'
							  ifTrue: [ XSWhiteSpaceFacet preserve ]
							  ifFalse: [ XSWhiteSpaceFacet collapse beFixed ]) };
					 yourself) ]
]

{ #category : 'private' }
XSBuiltInTypes class >> addStringTypesTo: aDictionary [

	| pattern |
	pattern := [ :string | { (XSPatternFacet value: { (self regexOn: string) }) } ].
	self
		derive: 'normalizedString'
		from: 'string'
		in: aDictionary
		with: { XSWhiteSpaceFacet replace }.
	self
		derive: 'token'
		from: 'normalizedString'
		in: aDictionary
		with: { XSWhiteSpaceFacet collapse }.
	self
		derive: 'language'
		from: 'token'
		in: aDictionary
		with: (pattern value: '[a-zA-Z]{1,8}(-[a-zA-Z0-9]{1,8})*').
	self
		derive: 'NMTOKEN'
		from: 'token'
		in: aDictionary
		with: (pattern value: '\c+').
	self
		derive: 'Name'
		from: 'token'
		in: aDictionary
		with: (pattern value: '\i\c*').
	self
		derive: 'NCName'
		from: 'Name'
		in: aDictionary
		with: (pattern value: '[\i-[:]][\c-[:]]*').
	#( 'ID' 'IDREF' 'ENTITY' ) do: [ :each |
			(self
				 derive: each
				 from: 'NCName'
				 in: aDictionary
				 with: #(  )) identityKind: each ]
]

{ #category : 'private' }
XSBuiltInTypes class >> anyNamespace [

	^ XSNamespaceConstraint any
]

{ #category : 'types' }
XSBuiltInTypes class >> anySimpleType [

	^ self named: 'anySimpleType'
]

{ #category : 'accessing' }
XSBuiltInTypes class >> anyType [
	"The type that all others derive from. It allows every content and every attribute."

	^ anyType ifNil: [ anyType := self newAnyType ]
]

{ #category : 'types' }
XSBuiltInTypes class >> boolean [

	^ self named: 'boolean'
]

{ #category : 'types' }
XSBuiltInTypes class >> date [

	^ self named: 'date'
]

{ #category : 'types' }
XSBuiltInTypes class >> dateTime [

	^ self named: 'dateTime'
]

{ #category : 'types' }
XSBuiltInTypes class >> decimal [

	^ self named: 'decimal'
]

{ #category : 'testing' }
XSBuiltInTypes class >> defines: anXSName [
	"Answer whether anXSName is the name of a type of the standard."

	^ (self typeNamed: anXSName) isNotNil
]

{ #category : 'private' }
XSBuiltInTypes class >> derive: aName from: aBaseName in: aDictionary with: aCollection [

	^ aDictionary at: aName put: ((aDictionary at: aBaseName) restriction
			   name: (XSName schema: aName);
			   facets: aCollection;
			   yourself)
]

{ #category : 'types' }
XSBuiltInTypes class >> double [

	^ self named: 'double'
]

{ #category : 'types' }
XSBuiltInTypes class >> duration [

	^ self named: 'duration'
]

{ #category : 'types' }
XSBuiltInTypes class >> integer [

	^ self named: 'integer'
]

{ #category : 'private' }
XSBuiltInTypes class >> integerRanges [
	"The types derived from integer: name, base type, least value and greatest value."

	^ {
		  { 'nonPositiveInteger'. 'integer'. nil. 0 }.
		  { 'negativeInteger'. 'nonPositiveInteger'. nil. -1 }.
		  {
			  'long'.
			  'integer'.
			  (2 raisedTo: 63) negated.
			  ((2 raisedTo: 63) - 1) }.
		  {
			  'int'.
			  'long'.
			  (2 raisedTo: 31) negated.
			  ((2 raisedTo: 31) - 1) }.
		  { 'short'. 'int'. -32768. 32767 }.
		  { 'byte'. 'short'. -128. 127 }.
		  { 'nonNegativeInteger'. 'integer'. 0. nil }.
		  {
			  'unsignedLong'.
			  'nonNegativeInteger'.
			  nil.
			  ((2 raisedTo: 64) - 1) }.
		  {
			  'unsignedInt'.
			  'unsignedLong'.
			  nil.
			  ((2 raisedTo: 32) - 1) }.
		  { 'unsignedShort'. 'unsignedInt'. nil. 65535 }.
		  { 'unsignedByte'. 'unsignedShort'. nil. 255 }.
		  { 'positiveInteger'. 'nonNegativeInteger'. 1. nil } }
]

{ #category : 'accessing' }
XSBuiltInTypes class >> named: aString [
	"Answer the built-in simple type with the local name aString. Signal KeyNotFound when there is none."

	^ self types at: aString
]

{ #category : 'private' }
XSBuiltInTypes class >> newAnySimpleType [

	^ XSAnySimpleType new
		  name: (XSName schema: 'anySimpleType');
		  facets: { XSWhiteSpaceFacet preserve };
		  anyType: self anyType;
		  yourself
]

{ #category : 'initialization' }
XSBuiltInTypes class >> newAnyType [

	| type wildcard |
	wildcard := XSWildcard new
		            constraint: self anyNamespace;
		            processContents: 'lax';
		            yourself.
	type := XSComplexType new.
	^ type
		  name: (XSName schema: 'anyType');
		  baseType: type;
		  isMixed: true;
		  attributeWildcard: wildcard;
		  particle: (XSParticle on: (XSSequence of: { (XSParticle on: wildcard from: 0 to: nil) }));
		  yourself
]

{ #category : 'private' }
XSBuiltInTypes class >> primitiveTypes [

	| result any |
	any := self newAnySimpleType.
	result := Dictionary new.
	result at: 'anySimpleType' put: any.
	self addPrimitiveTypesTo: result under: any.
	^ result
]

{ #category : 'private' }
XSBuiltInTypes class >> primitives [

	^ XSPrimitive primitives
]

{ #category : 'private' }
XSBuiltInTypes class >> regexOn: aString [

	^ XSRegex on: aString
]

{ #category : 'class initialization' }
XSBuiltInTypes class >> reset [

	<script>
	types := nil.
	anyType := nil
]

{ #category : 'types' }
XSBuiltInTypes class >> string [

	^ self named: 'string'
]

{ #category : 'types' }
XSBuiltInTypes class >> token [

	^ self named: 'token'
]

{ #category : 'accessing' }
XSBuiltInTypes class >> typeNamed: anXSName [
	"Answer the type of the standard with the expanded name anXSName, or nil. In contrast to named: this includes anyType."

	anXSName namespace = XSName schemaNamespace ifFalse: [ ^ nil ].
	anXSName localName = 'anyType' ifTrue: [ ^ self anyType ].
	^ self types at: anXSName localName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
XSBuiltInTypes class >> types [
	"All built-in simple types by their local names."

	^ types ifNil: [
			  types := self primitiveTypes.
			  self addDerivedTypesTo: types.
			  types ]
]
