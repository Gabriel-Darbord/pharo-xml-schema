"
I check the structure of a schema document: its elements, their order, their attributes and the types of these. This is what the schema for schemas of the standard says, as the table in my method definitionTable.

	XSSchemaGrammar default check: (XSNodeReader read: aString) ifInvalid: [ :node :rule :reason | ... ]

The rules between components are not mine, see XSSchemaBuilder.
"
Class {
	#name : 'XSSchemaGrammar',
	#superclass : 'Object',
	#instVars : [
		'definitions',
		'types',
		'steps'
	],
	#classInstVars : [
		'default'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSSchemaGrammar class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'class initialization' }
XSSchemaGrammar class >> reset [

	<script>
	default := nil
]

{ #category : 'private' }
XSSchemaGrammar >> builtInAttributes [

	^ XSBuiltInAttributes
]

{ #category : 'private' }
XSSchemaGrammar >> builtInTypes [

	^ XSBuiltInTypes
]

{ #category : 'checking' }
XSSchemaGrammar >> check: aNode as: aString ifInvalid: aBlock [

	| definition |
	definition := definitions at: aString.
	self checkAttributesOf: aNode with: definition ifInvalid: aBlock.
	definition content ifNil: [ ^ self ].
	aNode hasText ifTrue: [
		aBlock value: aNode value: 'cvc-complex-type.2.3' value: ('The element {1} has text in it' format: { aNode localName }) ].
	self checkChildrenOf: aNode with: definition ifInvalid: aBlock
]

{ #category : 'checking' }
XSSchemaGrammar >> check: aNode ifInvalid: aBlock [
	"Check the tree of a schema document. Evaluate aBlock with the element, the rule and the reason for each error."

	| identifiers |
	aNode name = (XSName schema: 'schema') ifFalse: [
		^ aBlock value: aNode value: 'schema_reference' value: 'The root of a schema document has to be the element schema' ].
	identifiers := Set new.
	self check: aNode as: 'schema' ifInvalid: aBlock.
	aNode withAllDo: [ :each |
			each isSchemaElement ifTrue: [
					(each at: 'id') ifNotNil: [ :id |
							(identifiers includes: id) ifTrue: [
								aBlock value: each value: 'cvc-id.2' value: ('The ID {1} is used twice' format: { id }) ].
							identifiers add: id ] ] ]
]

{ #category : 'checking' }
XSSchemaGrammar >> checkAttributesOf: aNode with: aDefinition ifInvalid: aBlock [

	aNode attributes keysAndValuesDo: [ :name :value |
			aDefinition attributes
				at: name
				ifPresent: [ :type |
						self
							checkValue: value
							of: name
							in: aNode
							type: type
							ifInvalid: aBlock ]
				ifAbsent: [
						aBlock value: aNode value: 'cvc-complex-type.3.2.1' value: ('The element {1} cannot have the attribute {2} here' format: {
									 aNode localName.
									 name }) ] ].
	aNode foreignAttributes keysAndValuesDo: [ :name :value |
			name namespace = XSName schemaNamespace ifTrue: [
				aBlock
					value: aNode
					value: 'cvc-complex-type.3.2.2'
					value: ('The attribute {1} cannot have a prefix' format: { name localName }) ].
			(self builtInAttributes named: name) ifNotNil: [ :declaration |
					self
						checkValue: value
						of: name
						in: aNode
						type: declaration type
						ifInvalid: aBlock ] ].
	aDefinition required do: [ :name |
			(aNode has: name) ifFalse: [
					aBlock value: aNode value: 'cvc-complex-type.4' value: ('The element {1} needs the attribute {2}' format: {
								 aNode localName.
								 name }) ] ]
]

{ #category : 'checking' }
XSSchemaGrammar >> checkChildrenOf: aNode with: aDefinition ifInvalid: aBlock [

	| terms |
	terms := { aDefinition content }.
	aNode children do: [ :child |
			| next |
			next := self stepsFrom: terms with: child.
			next ifEmpty: [
					aBlock value: child value: 'cvc-complex-type.2.4' value: ('The element {1} cannot stand here. {2}' format: {
								 child localName.
								 (self expectedFrom: terms) }).
					^ self checkRemainingChildrenOf: aNode with: aDefinition ifInvalid: aBlock ].
			self check: child as: next first key value ifInvalid: aBlock.
			terms := next collect: [ :each | each value ] ].
	(terms anySatisfy: [ :each | each isNullable ]) ifFalse: [
			aBlock value: aNode value: 'cvc-complex-type.2.4' value: ('The element {1} is not complete. {2}' format: {
						 aNode localName.
						 (self expectedFrom: terms) }) ]
]

{ #category : 'checking' }
XSSchemaGrammar >> checkRemainingChildrenOf: aNode with: aDefinition ifInvalid: aBlock [
	"After an error in the order nothing more is said about it here, since one mistake would give many errors."

	^ self
]

{ #category : 'checking' }
XSSchemaGrammar >> checkValue: aString of: aName in: aNode type: aType ifInvalid: aBlock [

	aType typedValueFrom: aString in: aNode context ifInvalid: [ :rule :reason |
			aBlock value: aNode value: rule value: ('The attribute {1}: {2}' format: {
						 aName.
						 reason }) ]
]

{ #category : 'initialization' }
XSSchemaGrammar >> definitionNamed: aName attributes: aString content: aContentString [
	"The attributes are written as name:type, with an exclamation mark at the end when they are required. The content * stands for anything; such an element is part of an annotation and has no id."

	| attributes required isOpen |
	attributes := Dictionary new.
	required := OrderedCollection new.
	isOpen := aContentString = '*'.
	(aString , (isOpen
		  ifTrue: [ '' ]
		  ifFalse: [ ' id:ID' ]) substrings: ' ') do: [ :each |
			| parts |
			parts := (each copyWithout: $!) splitOn: $:.
			attributes at: parts first put: (types at: parts last).
			each last = $! ifTrue: [ required add: parts first ] ].
	^ XSGrammarDefinition new
		  name: aName;
		  attributes: attributes;
		  required: required asArray;
		  content: (isOpen ifFalse: [ XSContentSyntax read: aContentString ]);
		  yourself
]

{ #category : 'initialization' }
XSSchemaGrammar >> definitionTable [
	"The schema for schemas: the name of a definition, its attributes and its content."

	| attributes model |
	attributes := '(attribute | attributeGroup:attributeGroupRef)*, anyAttribute?'.
	model := '(group:groupRef | all | choice | sequence)?, ' , attributes.
	^ {
		  { 'schema'. 'targetNamespace:anyURI version:token finalDefault:fullFinal blockDefault:block attributeFormDefault:form elementFormDefault:form'.
		  '(include | import | redefine | annotation)*, ((simpleType:topSimpleType | complexType:topComplexType | group | attributeGroup | element:topElement | attribute:topAttribute | notation), annotation*)*' }.
		  { 'include'. 'schemaLocation:anyURI!'. 'annotation?' }.
		  { 'import'. 'namespace:anyURI schemaLocation:anyURI'. 'annotation?' }.
		  { 'redefine'. 'schemaLocation:anyURI!'. '(annotation | simpleType:topSimpleType | complexType:topComplexType | group | attributeGroup)*' }.
		  { 'notation'. 'name:NCName! public:token system:anyURI'. 'annotation?' }.
		  { 'topElement'. 'name:NCName! type:QName substitutionGroup:QName default:string fixed:string nillable:boolean abstract:boolean final:derivation block:block'.
		  'annotation?, (simpleType | complexType)?, (unique | key | keyref)*' }.
		  { 'element'. 'name:NCName ref:QName type:QName minOccurs:nonNegativeInteger maxOccurs:max default:string fixed:string nillable:boolean block:block form:form'.
		  'annotation?, (simpleType | complexType)?, (unique | key | keyref)*' }.
		  { 'elementInAll'. 'name:NCName ref:QName type:QName minOccurs:zeroOrOne maxOccurs:zeroOrOne default:string fixed:string nillable:boolean block:block form:form'.
		  'annotation?, (simpleType | complexType)?, (unique | key | keyref)*' }.
		  { 'topAttribute'. 'name:NCName! type:QName default:string fixed:string'. 'annotation?, simpleType?' }.
		  { 'attribute'. 'name:NCName ref:QName type:QName use:use default:string fixed:string form:form'.
		  'annotation?, simpleType?' }.
		  {
			  'topComplexType'.
			  'name:NCName! abstract:boolean final:derivation block:derivation mixed:boolean'.
			  (String streamContents: [ :stream | stream << 'annotation?, (simpleContent | complexContent | (' << model << '))' ]) }.
		  {
			  'complexType'.
			  'mixed:boolean'.
			  (String streamContents: [ :stream | stream << 'annotation?, (simpleContent | complexContent | (' << model << '))' ]) }.
		  { 'simpleContent'. ''. 'annotation?, (restriction:simpleContentRestriction | extension:simpleContentExtension)' }.
		  { 'complexContent'. 'mixed:boolean'. 'annotation?, (restriction:complexContentDerivation | extension:complexContentDerivation)' }.
		  {
			  'complexContentDerivation'.
			  'base:QName!'.
			  ('annotation?, ' , model) }.
		  {
			  'simpleContentRestriction'.
			  'base:QName!'.
			  (String streamContents: [ :stream | stream << 'annotation?, simpleType?, ' << self facetSyntax << ', ' << attributes ]) }.
		  {
			  'simpleContentExtension'.
			  'base:QName!'.
			  ('annotation?, ' , attributes) }.
		  { 'group'. 'name:NCName!'. 'annotation?, (all:namedAll | choice:namedModel | sequence:namedModel)' }.
		  { 'groupRef'. 'ref:QName! minOccurs:nonNegativeInteger maxOccurs:max'. 'annotation?' }.
		  { 'all'. 'minOccurs:zeroOrOne maxOccurs:one'. 'annotation?, element:elementInAll*' }.
		  { 'namedAll'. ''. 'annotation?, element:elementInAll*' }.
		  { 'choice'. 'minOccurs:nonNegativeInteger maxOccurs:max'. 'annotation?, (element | group:groupRef | choice | sequence | any)*' }.
		  { 'sequence'. 'minOccurs:nonNegativeInteger maxOccurs:max'. 'annotation?, (element | group:groupRef | choice | sequence | any)*' }.
		  { 'namedModel'. ''. 'annotation?, (element | group:groupRef | choice | sequence | any)*' }.
		  { 'any'. 'namespace:namespaces processContents:process minOccurs:nonNegativeInteger maxOccurs:max'.
		  'annotation?' }.
		  { 'anyAttribute'. 'namespace:namespaces processContents:process'. 'annotation?' }.
		  {
			  'attributeGroup'.
			  'name:NCName!'.
			  ('annotation?, ' , attributes) }.
		  { 'attributeGroupRef'. 'ref:QName!'. 'annotation?' }.
		  { 'unique'. 'name:NCName!'. 'annotation?, selector, field+' }.
		  { 'key'. 'name:NCName!'. 'annotation?, selector, field+' }.
		  { 'keyref'. 'name:NCName! refer:QName!'. 'annotation?, selector, field+' }.
		  { 'selector'. 'xpath:string!'. 'annotation?' }.
		  { 'field'. 'xpath:string!'. 'annotation?' }.
		  { 'topSimpleType'. 'name:NCName! final:simpleFinal'. 'annotation?, (restriction | list | union)' }.
		  { 'simpleType'. ''. 'annotation?, (restriction | list | union)' }.
		  {
			  'restriction'.
			  'base:QName'.
			  ('annotation?, simpleType?, ' , self facetSyntax) }.
		  { 'list'. 'itemType:QName'. 'annotation?, simpleType?' }.
		  { 'union'. 'memberTypes:QNames'. 'annotation?, simpleType*' }.
		  { 'annotation'. ''. '(appinfo | documentation)*' }.
		  { 'appinfo'. 'source:anyURI'. '*' }.
		  { 'documentation'. 'source:anyURI'. '*' } }
]

{ #category : 'private' }
XSSchemaGrammar >> expectedFrom: aCollection [

	| names |
	names := (aCollection flatCollect: [ :term | (self linearFormOf: term) collect: [ :each | each key key ] ]) asSet
		         asSortedCollection.
	^ names ifEmpty: [ 'Nothing more is expected' ] ifNotEmpty: [ 'Expected is ' , (', ' join: names asArray) ]
]

{ #category : 'initialization' }
XSSchemaGrammar >> facetSyntax [

	^ '(length | minLength | maxLength | totalDigits | fractionDigits | minInclusive | minExclusive | maxInclusive | maxExclusive | enumeration | pattern | whiteSpace)*'
]

{ #category : 'initialization' }
XSSchemaGrammar >> facetTable [
	"The definitions of the facets, in the form of definitionTable."

	| value |
	^ (self facetSyntax substrings: '(|) *') collect: [ :each |
			  value := 'string'.
			  (each asLowercase endsWith: 'length') | (each = 'fractionDigits') ifTrue: [ value := 'nonNegativeInteger' ].
			  each = 'totalDigits' ifTrue: [ value := 'positiveInteger' ].
			  each = 'whiteSpace' ifTrue: [ value := 'whiteSpaceValue' ].
			  {
				  each.
				  (String streamContents: [ :stream |
						   stream << 'value:' << value << '!' << ((#( 'enumeration' 'pattern' ) includes: each)
							    ifTrue: [ '' ]
							    ifFalse: [ ' fixed:boolean' ]) ]).
				  'annotation?' } ]
]

{ #category : 'initialization' }
XSSchemaGrammar >> initialize [

	super initialize.
	steps := Dictionary new.
	types := self newTypes.
	definitions := Dictionary new.
	self definitionTable , self facetTable do: [ :each |
		definitions at: each first put: (self definitionNamed: each first attributes: each second content: each third) ]
]

{ #category : 'private' }
XSSchemaGrammar >> linearFormOf: aTerm [

	^ steps at: aTerm ifAbsentPut: [ aTerm linearForm collect: [ :each | each key symbol -> each value ] ]
]

{ #category : 'initialization' }
XSSchemaGrammar >> newNamespacesType [
	"The type of the attribute namespace of a wildcard."

	| special item |
	special := [ :pattern | self builtInTypes token restrictedWith: { (XSPatternFacet value: { (self regexClass on: pattern) }) } ].
	item := XSUnionType of: {
			        (special value: '##targetNamespace|##local').
			        ((self builtInTypes named: 'anyURI') restrictedWith:
				         { (XSPatternFacet value: { (self regexClass on: '([^#]|#[^#]).*|#?') }) }) }.
	^ XSUnionType of: {
			  (special value: '##any|##other').
			  (XSListType of: item) }
]

{ #category : 'initialization' }
XSSchemaGrammar >> newTypes [
	"The types of the attributes by the names that definitionTable uses. Most are built-in types, and some are given by a pattern."

	| result |
	result := self builtInTypes types copy.
	#( 'form' 'qualified|unqualified' 'use' 'optional|prohibited|required' 'process' 'lax|skip|strict' 'block' '#all|((extension|restriction|substitution)( (extension|restriction|substitution))*)?'
	   'derivation' '#all|((extension|restriction)( (extension|restriction))*)?'
	   'simpleFinal' '#all|((list|union|restriction)( (list|union|restriction))*)?'
	   'fullFinal' '#all|((extension|restriction|list|union)( (extension|restriction|list|union))*)?'
	   'max' 'unbounded|\+?[0-9]+|-0+' 'zeroOrOne' '\+?0*[01]|-0+' 'one' '\+?0*1' 'whiteSpaceValue' 'preserve|replace|collapse' )
		pairsDo: [ :name :pattern |
			result at: name put: (self builtInTypes token restrictedWith: { (XSPatternFacet value: { (self regexClass on: pattern) }) }) ].
	result at: 'QNames' put: (XSListType of: (self builtInTypes named: 'QName')).
	result at: 'namespaces' put: self newNamespacesType.
	^ result
]

{ #category : 'private' }
XSSchemaGrammar >> regexClass [

	^ XSRegex
]

{ #category : 'private' }
XSSchemaGrammar >> stepsFrom: aCollection with: aNode [
	"Answer an association from the leaf symbol to the next term for each way in which aNode can follow."

	aNode isSchemaElement ifFalse: [ ^ #(  ) ].
	^ aCollection flatCollect: [ :term | (self linearFormOf: term) select: [ :each | each key key = aNode localName ] ]
]
