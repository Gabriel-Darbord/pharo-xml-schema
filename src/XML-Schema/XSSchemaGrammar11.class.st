"
I say which elements and attributes a schema document of XML Schema 1.1 can have. I add to the tables of version 1.0.
"
Class {
	#name : 'XSSchemaGrammar11',
	#superclass : 'XSSchemaGrammar',
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'private' }
XSSchemaGrammar11 >> builtInAttributes [

	^ XSBuiltInAttributes11
]

{ #category : 'private' }
XSSchemaGrammar11 >> builtInTypes [

	^ XSBuiltInTypes11
]

{ #category : 'table' }
XSSchemaGrammar11 >> changedDefinitions [

	^ self documentDefinitions , self declarationDefinitions , self typeDefinitions , self contentDefinitions
]

{ #category : 'table' }
XSSchemaGrammar11 >> contentDefinitions [

	^ {
		  { 'all'. 'minOccurs:zeroOrOne maxOccurs:zeroOrOne'. 'annotation?, (element | any | group:groupInAll)*' }.
		  { 'namedAll'. ''. 'annotation?, (element | any | group:groupInAll)*' }.
		  { 'groupInAll'. 'ref:QName! minOccurs:one maxOccurs:one'. 'annotation?' }.
		  { 'any'. 'namespace:namespaces notNamespace:notNamespaces notQName:notNames processContents:process minOccurs:nonNegativeInteger maxOccurs:max'.
		  'annotation?' }.
		  { 'openAny'. 'namespace:namespaces notNamespace:notNamespaces notQName:notNames processContents:process'.
		  'annotation?' }.
		  { 'anyAttribute'. 'namespace:namespaces notNamespace:notNamespaces notQName:notAttributeNames processContents:process'.
		  'annotation?' } }
]

{ #category : 'table' }
XSSchemaGrammar11 >> declarationDefinitions [

	^ {
		  { 'topElement'. 'name:NCName! type:QName substitutionGroup:QNames default:string fixed:string nillable:boolean abstract:boolean final:derivation block:block'.
		  'annotation?, (simpleType | complexType)?, alternative*, (unique | key | keyref)*' }.
		  { 'element'. 'name:NCName ref:QName type:QName minOccurs:nonNegativeInteger maxOccurs:max default:string fixed:string nillable:boolean block:block form:form targetNamespace:anyURI'.
		  'annotation?, (simpleType | complexType)?, alternative*, (unique | key | keyref)*' }.
		  { 'topAttribute'. 'name:NCName! type:QName default:string fixed:string inheritable:boolean'.
		  'annotation?, simpleType?' }.
		  { 'attribute'. 'name:NCName ref:QName type:QName use:use default:string fixed:string form:form targetNamespace:anyURI inheritable:boolean'.
		  'annotation?, simpleType?' }.
		  { 'alternative'. 'test:string type:QName xpathDefaultNamespace:xpathNamespace'.
		  'annotation?, (simpleType | complexType)?' }.
		  { 'unique'. 'name:NCName ref:QName'. 'annotation?, (selector, field+)?' }.
		  { 'key'. 'name:NCName ref:QName'. 'annotation?, (selector, field+)?' }.
		  { 'keyref'. 'name:NCName ref:QName refer:QName'. 'annotation?, (selector, field+)?' }.
		  { 'selector'. 'xpath:string! xpathDefaultNamespace:xpathNamespace'. 'annotation?' }.
		  { 'field'. 'xpath:string! xpathDefaultNamespace:xpathNamespace'. 'annotation?' } }
]

{ #category : 'initialization' }
XSSchemaGrammar11 >> definitionTable [
	"The rows of version 1.0, with other ones for the elements that version 1.1 changes or adds."

	| own names |
	own := self changedDefinitions.
	names := own collect: [ :each | each first ].
	^ (super definitionTable reject: [ :each | names includes: each first ]) , own
]

{ #category : 'table' }
XSSchemaGrammar11 >> documentDefinitions [

	^ {
		  { 'schema'. 'targetNamespace:anyURI version:token finalDefault:fullFinal blockDefault:block attributeFormDefault:form elementFormDefault:form defaultAttributes:QName xpathDefaultNamespace:xpathNamespace'.
		  '(include | import | redefine | override | annotation)*, (defaultOpenContent, annotation*)?, ((simpleType:topSimpleType | complexType:topComplexType | group | attributeGroup | element:topElement | attribute:topAttribute | notation), annotation*)*' }.
		  { 'override'. 'schemaLocation:anyURI!'. '(annotation | simpleType:topSimpleType | complexType:topComplexType | group | attributeGroup | element:topElement | attribute:topAttribute | notation)*' }.
		  { 'defaultOpenContent'. 'appliesToEmpty:boolean mode:defaultOpenMode'. 'annotation?, any:openAny' } }
]

{ #category : 'initialization' }
XSSchemaGrammar11 >> facetSyntax [

	^ '(length | minLength | maxLength | totalDigits | fractionDigits | minInclusive | minExclusive | maxInclusive | maxExclusive | enumeration | pattern | whiteSpace | explicitTimezone | assertion)*'
]

{ #category : 'initialization' }
XSSchemaGrammar11 >> facetTable [
	"The assertion has a row of its own in typeDefinitions, since it has a test and no value."

	^ (super facetTable reject: [ :each | each first = 'assertion' ]) collect: [ :each |
			  each first = 'explicitTimezone'
				  ifTrue: [ { 'explicitTimezone'. 'value:timezoneValue! fixed:boolean'. 'annotation?' } ]
				  ifFalse: [ each ] ]
]

{ #category : 'initialization' }
XSSchemaGrammar11 >> newTypes [

	| result special item |
	result := super newTypes.
	special := [ :pattern | self builtInTypes token restrictedWith: { (XSPatternFacet value: { (self regexClass on: pattern) }) } ].
	#( 'openMode' 'none|interleave|suffix' 'defaultOpenMode' 'interleave|suffix' 'timezoneValue' 'optional|required|prohibited'
	   'simpleFinal' '#all|((extension|list|union|restriction)( (extension|list|union|restriction))*)?' ) pairsDo: [ :name :pattern |
		result at: name put: (special value: pattern) ].
	result at: 'xpathNamespace' put: (XSUnionType of: {
				 (special value: '##defaultNamespace|##targetNamespace|##local').
				 (self builtInTypes named: 'anyURI') }).
	item := (result at: 'namespaces') memberTypes last itemType.
	result at: 'notNamespaces' put: ((XSListType of: item) restrictedWith: { (XSMinLengthFacet value: 1) }).
	{
		('notNames' -> '##defined|##definedSibling').
		('notAttributeNames' -> '##defined') } do: [ :each |
			result at: each key put: ((XSListType of: (XSUnionType of: {
							   (self builtInTypes named: 'QName').
							   (special value: each value) })) restrictedWith: { (XSMinLengthFacet value: 1) }) ].
	^ result
]

{ #category : 'private' }
XSSchemaGrammar11 >> regexClass [

	^ XSRegex11
]

{ #category : 'table' }
XSSchemaGrammar11 >> typeDefinitions [

	| attributes model anyContent |
	attributes := '(attribute | attributeGroup:attributeGroupRef)*, anyAttribute?'.
	model := 'openContent?, (group:groupRef | all | choice | sequence)?, ' , attributes , ', assert*'.
	anyContent := 'annotation?, (simpleContent | complexContent | (' , model , '))'.
	^ {
		  {
			  'topComplexType'.
			  'name:NCName! abstract:boolean final:derivation block:derivation mixed:boolean defaultAttributesApply:boolean'.
			  anyContent }.
		  {
			  'complexType'.
			  'mixed:boolean defaultAttributesApply:boolean'.
			  anyContent }.
		  {
			  'complexContentRestriction'.
			  'base:QName!'.
			  ('annotation?, (openContent?, (group:groupRef | all | choice | sequence))?, ' , attributes , ', assert*') }.
		  { 'complexContent'. 'mixed:boolean'. 'annotation?, (restriction:complexContentRestriction | extension:complexContentDerivation)' }.
		  {
			  'complexContentDerivation'.
			  'base:QName!'.
			  ('annotation?, ' , model) }.
		  {
			  'simpleContentRestriction'.
			  'base:QName!'.
			  ('annotation?, simpleType?, {1}, {2}, assert*' format: {
					   self facetSyntax.
					   attributes }) }.
		  {
			  'simpleContentExtension'.
			  'base:QName!'.
			  ('annotation?, ' , attributes , ', assert*') }.
		  { 'openContent'. 'mode:openMode'. 'annotation?, any:openAny?' }.
		  { 'assert'. 'test:string xpathDefaultNamespace:xpathNamespace'. 'annotation?' }.
		  { 'assertion'. 'test:string xpathDefaultNamespace:xpathNamespace'. 'annotation?' } }
]
