"
I turn the definitions of schema documents into the components of a schema, and check the rules between them. Simple and complex types have their own builders that work for me.

I build a component when somebody needs it first. The type of an element comes later, from a queue, since a type can contain an element of the same type. At the end I check what needs whole types: derivations, content models and default values.
"
Class {
	#name : 'XSSchemaBuilder',
	#superclass : 'Object',
	#instVars : [
		'definitions',
		'problems',
		'schema',
		'queue',
		'pendingTypes',
		'complexTypes',
		'elements',
		'simpleTypeBuilder',
		'complexTypeBuilder'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'building' }
XSSchemaBuilder >> addSubstitutes [
	"Tell each element declaration which others may stand in its place."

	(self definitionsOf: 'element') do: [ :definition |
			| element |
			element := definition component.
			(element isNotNil and: [ self isPossibleSubstitute: element ]) ifTrue: [
				element allHeads do: [ :head | (element isSubstitutableFor: head) ifTrue: [ head substitutes at: element name put: element ] ] ] ]
]

{ #category : 'declarations' }
XSSchemaBuilder >> attributeFrom: aNode named: anXSName [

	| attribute |
	attribute := XSAttributeDeclaration new
		             name: anXSName;
		             type: (self simpleTypeOf: aNode);
		             yourself.
	anXSName localName = 'xmlns' ifTrue: [ self problem: 'no-xmlns' reason: 'An attribute cannot have the name xmlns' node: aNode ].
	anXSName namespace = XSName instanceNamespace ifTrue: [
		self problem: 'no-xsi' reason: 'A schema cannot declare attributes of the namespace of xsi:type' node: aNode ].
	self checkUseOf: attribute type at: aNode.
	attribute constraint: (self constraintFrom: aNode for: attribute type rule: 'a-props-correct').
	^ attribute
]

{ #category : 'declarations' }
XSSchemaBuilder >> attributeUseFrom: aNode [
	"Answer the use of an attribute in a complex type or in a group, or nil when aNode is wrong. The default or fixed value of a local attribute belongs to its use, not to its declaration."

	| use |
	self checkAttributeUse: aNode.
	use := XSAttributeUse new
		       isRequired: (aNode at: 'use') = 'required';
		       yourself.
	(aNode has: 'ref')
		ifTrue: [
				use declaration: ((self componentNamed: (aNode at: 'ref') kind: 'attribute' at: aNode) ifNil: [ ^ nil ]).
				use constraint: (self constraintFrom: aNode for: use type rule: 'a-props-correct').
				self checkFixedValueOf: use at: aNode ]
		ifFalse: [
				| declaration |
				declaration := self attributeFrom: aNode named: (self localNameOf: aNode ifQualified: aNode document qualifiesAttributes).
				use
					declaration: declaration;
					constraint: declaration constraint.
				declaration constraint: nil ].
	^ use
]

{ #category : 'building' }
XSSchemaBuilder >> build [
	"Answer the schema with all components. My problems tell whether it can be used."

	self kinds do: [ :kind | (self definitionsOf: kind) valuesDo: [ :each | self componentOf: each ] ].
	[ queue isEmpty ] whileFalse: [ queue removeFirst value ].
	self addSubstitutes.
	problems ifEmpty: [
			self checkerClass new
				builder: self;
				check ].
	self kinds do: [ :kind |
		(self definitionsOf: kind) do: [ :each | each component ifNotNil: [ :component | schema at: kind add: component ] ] ].
	^ schema
]

{ #category : 'finding' }
XSSchemaBuilder >> build: aDefinition [

	| node |
	node := aDefinition node.
	node localName = 'simpleType' ifTrue: [ ^ simpleTypeBuilder typeFrom: node named: aDefinition name ].
	node localName = 'complexType' ifTrue: [ ^ complexTypeBuilder typeFrom: node named: aDefinition name ].
	node localName = 'element' ifTrue: [
			^ (self elementFrom: node named: aDefinition name)
				  isGlobal: true;
				  yourself ].
	node localName = 'attribute' ifTrue: [
			^ (self attributeFrom: node named: aDefinition name)
				  isGlobal: true;
				  yourself ].
	node localName = 'attributeGroup' ifTrue: [ ^ complexTypeBuilder attributeGroupFrom: node named: aDefinition name ].
	node localName = 'group' ifTrue: [ ^ self groupFrom: node named: aDefinition name ].
	node localName = 'notation' ifTrue: [ ^ self notationFrom: node named: aDefinition name ].
	^ self identityConstraintFrom: node named: aDefinition name
]

{ #category : 'accessing' }
XSSchemaBuilder >> builtInTypes [

	^ self version builtInTypes
]

{ #category : 'declarations' }
XSSchemaBuilder >> checkAttributeUse: aNode [

	(aNode has: 'ref') = (aNode has: 'name') ifTrue: [
		self problem: 'src-attribute.3.1' reason: 'An attribute needs either the attribute name or the attribute ref' node: aNode ].
	((aNode has: 'ref') and: [ (aNode has: 'type') or: [ (aNode has: 'form') or: [ (aNode childNamed: 'simpleType') isNotNil ] ] ])
		ifTrue: [ self problem: 'src-attribute.3.2' reason: 'A reference to an attribute cannot have a type or a form' node: aNode ].
	((aNode has: 'default') and: [ (aNode at: 'use' ifAbsent: [ 'optional' ]) ~= 'optional' ]) ifTrue: [
		self problem: 'src-attribute.2' reason: 'Only an optional attribute can have a default value' node: aNode ]
]

{ #category : 'declarations' }
XSSchemaBuilder >> checkFixedValueOf: aUse at: aNode [
	"When the declaration has a fixed value, its use cannot say something else."

	| fixed |
	fixed := aUse declaration constraint.
	(fixed isNil or: [ fixed isFixed not or: [ aUse ownConstraint isNil ] ]) ifTrue: [ ^ self ].
	(aUse ownConstraint isFixed and: [ aUse ownConstraint hasSameValueAs: fixed ]) ifFalse: [
			self
				problem: 'au-props-correct.2'
				reason: ('The declaration of the attribute {1} has another fixed value' format: { aUse name })
				node: aNode ]
]

{ #category : 'redefining' }
XSSchemaBuilder >> checkRedefinedGroup: aDefinition [
	"A redefined group contains the group that it replaces exactly once, or else it restricts it."

	| references rule |
	rule := aDefinition kind = 'group'
		        ifTrue: [ 'src-redefine.6' ]
		        ifFalse: [ 'src-redefine.7' ].
	references := OrderedCollection new.
	aDefinition node withContentsDo: [ :each |
			(each localName = aDefinition kind and: [
				 (each has: 'ref') and: [ (each document resolve: (each at: 'ref') at: each) = aDefinition name ] ]) ifTrue: [
				references add: each ] ].
	references size > 1 ifTrue: [
		^ self problem: rule , '.1.1' reason: 'A redefined group can refer to itself only once' node: references second ].
	references ifEmpty: [ ^ self later: [ self checkRestrictedGroup: aDefinition rule: rule , '.2.2' ] ].
	((references first at: 'minOccurs' ifAbsent: [ '1' ]) asInteger = 1 and: [
		 (references first at: 'maxOccurs' ifAbsent: [ '1' ]) = '1' ]) ifFalse: [
			self
				problem: rule , '.1.2'
				reason: 'The reference of a redefined group to itself cannot have other counts than 1'
				node: references first ]
]

{ #category : 'redefining' }
XSSchemaBuilder >> checkRedefinedType: aDefinition [
	"A redefined type has to derive from the type that it replaces."

	| type original |
	type := aDefinition component.
	original := aDefinition original component.
	(type isNotNil and: [ type baseType == original and: [ original isNotNil ] ]) ifFalse: [
			self
				problem: 'src-redefine.5'
				reason: ('The type {1} has to derive from the type that it redefines' format: { aDefinition name })
				node: aDefinition node ]
]

{ #category : 'redefining' }
XSSchemaBuilder >> checkRedefinition: aDefinition [

	aDefinition kind = 'type' ifTrue: [ ^ self checkRedefinedType: aDefinition ].
	self checkRedefinedGroup: aDefinition
]

{ #category : 'redefining' }
XSSchemaBuilder >> checkRestrictedGroup: aDefinition rule: aRule [

	| derived original |
	derived := aDefinition component.
	original := self componentOf: aDefinition original.
	(derived isNil or: [ original isNil ]) ifTrue: [ ^ self ].
	self later: [
			(self problemOf: derived asRestrictionOf: original) ifNotNil: [ :problem |
					self
						problem: aRule
						reason: ('The group {1} is no restriction of the group that it redefines. {2}' format: {
									 aDefinition name.
									 problem reason })
						node: aDefinition node ] ]
]

{ #category : 'errors' }
XSSchemaBuilder >> checkUseOf: aSimpleType at: aNode [

	aSimpleType needsEnumeration ifTrue: [
			self
				problem: 'enumeration-required-notation'
				reason: 'Only a restriction of NOTATION that lists its values can be used'
				node: aNode ]
]

{ #category : 'accessing' }
XSSchemaBuilder >> checkerClass [

	^ XSSchemaChecker
]

{ #category : 'accessing' }
XSSchemaBuilder >> complexTypeBuilder [
	^ complexTypeBuilder
]

{ #category : 'accessing' }
XSSchemaBuilder >> complexTypeBuilderClass [

	^ XSComplexTypeBuilder
]

{ #category : 'accessing' }
XSSchemaBuilder >> complexTypes [
	"Associations from each complex type, also those without a name, to its element in a schema document."

	^ complexTypes
]

{ #category : 'finding' }
XSSchemaBuilder >> componentNamed: aString kind: aKind at: aNode [
	"Answer the component that the qualified name aString in aNode refers to. When there is none, note the problem and answer nil."

	| name definition |
	name := aNode document resolve: aString at: aNode.
	(self does: aNode see: name namespace) ifFalse: [
			self
				problem: 'src-resolve.4'
				reason: ('The name {1} refers to a namespace that the document does not import' format: { name })
				node: aNode.
			^ nil ].
	aKind = 'type' ifTrue: [ (self builtInTypes typeNamed: name) ifNotNil: [ :type | ^ type ] ].
	definition := (self definitionsOf: aKind) at: name ifAbsent: [
			              aKind = 'attribute' ifTrue: [
				              (self version builtInAttributes named: name) ifNotNil: [ :attribute | ^ attribute ] ].
			              self
				              problem: 'src-resolve.1'
				              reason: ('There is no {1} with the name {2}' format: {
							               aKind.
							               name })
				              node: aNode.
			              ^ nil ].
	^ self componentOf: (self definitionFor: aNode from: definition)
]

{ #category : 'finding' }
XSSchemaBuilder >> componentOf: aDefinition [
	"Answer the component of aDefinition, and build it when nobody did so before. Answer nil when it needs itself."

	aDefinition component ifNotNil: [ :component | ^ component ].
	aDefinition isBuilding ifTrue: [
			self reportCircular: aDefinition.
			^ nil ].
	aDefinition isBuilding: true.
	aDefinition component: (self build: aDefinition).
	aDefinition isBuilding: false.
	aDefinition original ifNotNil: [ self checkRedefinition: aDefinition ].
	^ aDefinition component
]

{ #category : 'identity constraints' }
XSSchemaBuilder >> connect: aKeyref from: aNode [

	| key |
	key := (self componentNamed: (aNode at: 'refer') kind: 'identityConstraint' at: aNode) ifNil: [ ^ self ].
	key isKeyref ifTrue: [ ^ self problem: 'src-resolve.1' reason: 'A keyref has to refer to a key or unique constraint' node: aNode ].
	key fields size = aKeyref fields size ifFalse: [
		self problem: 'c-props-correct.2' reason: 'A keyref needs as many fields as the constraint that it refers to' node: aNode ].
	aKeyref refer: key
]

{ #category : 'declarations' }
XSSchemaBuilder >> constraintFrom: aNode for: aType rule: aRule [
	"Answer the default or fixed value of an attribute, or nil."

	| constraint |
	constraint := self constraintFrom: aNode ifBoth: 'src-attribute.1'.
	constraint ifNil: [ ^ nil ].
	(self forbidsManyIdentifiers and: [ aType isDerivedFromID ]) ifTrue: [
		self problem: aRule , '.3' reason: 'An attribute of the type ID cannot have a default or fixed value' node: aNode ].
	constraint value: (aType typedValueFrom: constraint lexical in: aNode context ifInvalid: [ :rule :reason |
				 self
					 refuseValueFor: rule
					 reason: reason
					 as: aRule , '.2'
					 node: aNode.
				 nil ]).
	^ constraint
]

{ #category : 'declarations' }
XSSchemaBuilder >> constraintFrom: aNode ifBoth: aRule [
	"Answer the default or fixed value of aNode as a string only, or nil."

	((aNode has: 'default') and: [ aNode has: 'fixed' ]) ifTrue: [
		self problem: aRule reason: 'The attributes default and fixed exclude each other' node: aNode ].
	(aNode has: 'fixed') ifTrue: [
			^ XSValueConstraint new
				  lexical: (aNode literalAt: 'fixed');
				  isFixed: true;
				  yourself ].
	(aNode has: 'default') ifTrue: [
			^ XSValueConstraint new
				  lexical: (aNode literalAt: 'default');
				  isFixed: false;
				  yourself ].
	^ nil
]

{ #category : 'private' }
XSSchemaBuilder >> definitionFor: aNode from: aDefinition [
	"Answer the definition that a name in aNode means. A definition in a redefine means the one that it replaces, which can be from a redefine itself."

	| each |
	each := aDefinition.
	[ each original isNotNil ] whileTrue: [
		(self isReference: aNode toOriginalOf: each) ifTrue: [ ^ each original ].
		each := each original ].
	^ aDefinition
]

{ #category : 'initialization' }
XSSchemaBuilder >> definitions: aDictionary problems: aCollection [
	"Set the definitions by their kinds and names, and the collection that gets the problems."

	definitions := aDictionary.
	problems := aCollection
]

{ #category : 'accessing' }
XSSchemaBuilder >> definitionsOf: aString [

	^ definitions at: aString ifAbsent: [ Dictionary new ]
]

{ #category : 'declarations' }
XSSchemaBuilder >> derivationsIn: aString from: aCollection [
	"Answer the ways of derivation that aString lists. Those that are not in aCollection have no meaning here."

	aString = '#all' ifTrue: [ ^ aCollection ].
	^ aCollection select: [ :each | (aString substrings: ' ') includes: each ]
]

{ #category : 'resolving' }
XSSchemaBuilder >> does: aNode see: aNamespace [
	"Answer whether a name in aNode may refer to a component of aNamespace."

	^ aNode sees: aNamespace
]

{ #category : 'declarations' }
XSSchemaBuilder >> elementFrom: aNode named: anXSName [

	| element document |
	document := aNode document.
	element := XSElementDeclaration new
		           name: anXSName;
		           isNillable: (aNode flagAt: 'nillable');
		           isAbstract: (aNode flagAt: 'abstract');
		           block:
			           (self
				            derivationsIn: (aNode at: 'block' ifAbsent: [ document blockDefault ])
				            from: #( 'extension' 'restriction' 'substitution' ));
		           final:
			           (self derivationsIn: (aNode at: 'final' ifAbsent: [ document finalDefault ]) from: #( 'extension' 'restriction' ));
		           constraint: (self constraintFrom: aNode ifBoth: 'src-element.1');
		           yourself.
	((aNode has: 'type') and: [ (aNode childNamed: 'simpleType') isNotNil or: [ (aNode childNamed: 'complexType') isNotNil ] ])
		ifTrue: [
		self problem: 'src-element.3' reason: 'An element can have the attribute type or a child with a type, but not both' node: aNode ].
	element heads: (self headsFrom: aNode).
	element identityConstraints: (self identityConstraintsFrom: aNode).
	pendingTypes at: element put: aNode.
	elements add: element -> aNode.
	self later: [ self typeOf: element ].
	^ element
]

{ #category : 'accessing' }
XSSchemaBuilder >> elements [
	"Associations from each element declaration to its element in a schema document."

	^ elements
]

{ #category : 'testing' }
XSSchemaBuilder >> forbidsManyIdentifiers [
	"Answer whether a type can have one attribute of the type ID only, and whether an ID can have no default value."

	^ true
]

{ #category : 'particles' }
XSSchemaBuilder >> groupFrom: aNode named: anXSName [

	^ XSGroupDefinition new
		  name: anXSName;
		  group: (self modelGroupFrom: aNode contents first);
		  yourself
]

{ #category : 'building' }
XSSchemaBuilder >> headsFrom: aNode [
	"The attribute has one name in version 1.0, and any number of them in version 1.1."

	^ ((aNode at: 'substitutionGroup' ifAbsent: [ ^ #(  ) ]) substrings collect: [ :each |
		   self componentNamed: each kind: 'element' at: aNode ]) reject: [ :each | each isNil ]
]

{ #category : 'identity constraints' }
XSSchemaBuilder >> identityConstraintFrom: aNode named: anXSName [

	| constraint |
	constraint := ({
		               ('unique' -> XSUnique).
		               ('key' -> XSKey).
		               ('keyref' -> XSKeyref) } asDictionary at: aNode localName) new
		              name: anXSName;
		              selector: (self pathFrom: (aNode childNamed: 'selector'));
		              fields: ((aNode childrenNamed: 'field') asArray collect: [ :each | self pathFrom: each ]);
		              yourself.
	aNode localName = 'keyref' ifTrue: [ self later: [ self connect: constraint from: aNode ] ].
	^ constraint
]

{ #category : 'identity constraints' }
XSSchemaBuilder >> identityConstraintsFrom: aNode [

	^ aNode children asArray
		  select: [ :each | #( 'unique' 'key' 'keyref' ) includes: each localName ]
		  thenCollect: [ :each |
		  self componentOf: ((self definitionsOf: 'identityConstraint') at: (aNode document nameFor: (each at: 'name'))) ]
]

{ #category : 'initialization' }
XSSchemaBuilder >> initialize [

	super initialize.
	schema := XSSchema new version: self version.
	queue := OrderedCollection new.
	pendingTypes := IdentityDictionary new.
	complexTypes := OrderedCollection new.
	elements := OrderedCollection new.
	simpleTypeBuilder := self simpleTypeBuilderClass new
		                     builder: self;
		                     yourself.
	complexTypeBuilder := self complexTypeBuilderClass new
		                      builder: self;
		                      yourself
]

{ #category : 'particles' }
XSSchemaBuilder >> innerParticleFrom: aNode [
	"Answer a particle inside of a model group. There all is not allowed."

	| particle |
	particle := self particleFrom: aNode.
	(particle isNotNil and: [ particle kind = 'all' ]) ifTrue: [
		self problem: 'cos-all-limited.1.2' reason: 'The group all has to be the whole content of a type' node: aNode ].
	^ particle
]

{ #category : 'declarations' }
XSSchemaBuilder >> isNotation: anXSName [

	^ (self definitionsOf: 'notation') includesKey: anXSName
]

{ #category : 'substitution groups' }
XSSchemaBuilder >> isPossibleSubstitute: anElement [
	"An abstract element can stand in no document. In version 1.0 it belongs to no substitution group either."

	^ anElement isAbstract not
]

{ #category : 'finding' }
XSSchemaBuilder >> isReference: aNode toOriginalOf: aDefinition [
	"In a redefine a definition that names itself means the one that it replaces. For a type only its base counts, and not the types of the elements in it."

	aNode redefinition == aDefinition node ifFalse: [ ^ false ].
	aDefinition kind = 'type' ifFalse: [ ^ true ].
	^ (#( 'restriction' 'extension' ) includes: aNode localName) and: [
		  aNode parent == aDefinition node or: [ aNode parent parent == aDefinition node ] ]
]

{ #category : 'accessing' }
XSSchemaBuilder >> kinds [

	^ #( 'notation' 'attribute' 'type' 'attributeGroup' 'group' 'element' 'identityConstraint' )
]

{ #category : 'building' }
XSSchemaBuilder >> later: aBlock [
	"Evaluate aBlock when the component that is built now is complete."

	queue addLast: aBlock
]

{ #category : 'particles' }
XSSchemaBuilder >> localElementFrom: aNode [

	(aNode has: 'ref') = (aNode has: 'name') ifTrue: [
			self problem: 'src-element.2.1' reason: 'An element needs either the attribute name or the attribute ref' node: aNode.
			^ nil ].
	(aNode has: 'ref') ifFalse: [
		^ self elementFrom: aNode named: (self localNameOf: aNode ifQualified: aNode document qualifiesElements) ].
	((#( 'nillable' 'default' 'fixed' 'form' 'block' 'type' ) anySatisfy: [ :each | aNode has: each ]) or: [ aNode contents isNotEmpty ])
		ifTrue: [
				self
					problem: 'src-element.2.2'
					reason: 'A reference to an element can only have the attributes minOccurs, maxOccurs and id'
					node: aNode ].
	^ self componentNamed: (aNode at: 'ref') kind: 'element' at: aNode
]

{ #category : 'declarations' }
XSSchemaBuilder >> localNameOf: aNode ifQualified: aBoolean [
	"Answer the expanded name of a local declaration. Its attribute form counts more than the default of the document."

	| name isQualified |
	name := aNode at: 'name' ifAbsent: [ '' ].
	isQualified := (aNode at: 'form') ifNil: [ aBoolean ] ifNotNil: [ :form | form = 'qualified' ].
	^ isQualified
		  ifTrue: [ aNode document nameFor: name ]
		  ifFalse: [ XSName localName: name ]
]

{ #category : 'particles' }
XSSchemaBuilder >> modelGroupFrom: aNode [

	| class |
	class := {
		         ('all' -> XSAll).
		         ('choice' -> XSChoice).
		         ('sequence' -> XSSequence) } asDictionary at: aNode localName.
	^ class of: (aNode contents asArray collect: [ :each | self innerParticleFrom: each ] thenReject: [ :each | each isNil ])
]

{ #category : 'building' }
XSSchemaBuilder >> namespaceConstraintClass [

	^ XSNamespaceConstraint
]

{ #category : 'building' }
XSSchemaBuilder >> namespacesIn: aString at: aNode [
	"Answer the namespaces that the words of aString mean."

	| target |
	target := aNode document targetNamespace.
	^ aString substrings collect: [ :each |
			  each = '##targetNamespace'
				  ifTrue: [ target ]
				  ifFalse: [
						  each = '##local'
							  ifTrue: [ '' ]
							  ifFalse: [ each ] ] ]
]

{ #category : 'declarations' }
XSSchemaBuilder >> notationFrom: aNode named: anXSName [

	(aNode has: 'public') | (aNode has: 'system') ifFalse: [
		self problem: 'n-props-correct' reason: 'A notation needs the attribute public or the attribute system' node: aNode ].
	^ XSNotation new
		  name: anXSName;
		  publicId: (aNode at: 'public');
		  systemId: (aNode at: 'system');
		  yourself
]

{ #category : 'particles' }
XSSchemaBuilder >> particleFrom: aNode [
	"Answer the particle for an element of a content model. Answer nil when it can never occur."

	| min max term |
	min := (aNode at: 'minOccurs' ifAbsent: [ '1' ]) asInteger.
	max := aNode at: 'maxOccurs' ifAbsent: [ '1' ].
	max := max = 'unbounded' ifFalse: [ max asInteger ].
	(max isNotNil and: [ min > max ]) ifTrue: [
		self problem: 'p-props-correct.2.1' reason: 'minOccurs is greater than maxOccurs' node: aNode ].
	term := (self termFrom: aNode) ifNil: [ ^ nil ].
	max = 0 ifTrue: [ ^ nil ].
	(term kind = 'all' and: [ max ~= 1 ]) ifTrue: [
		self problem: 'cos-all-limited.1.2' reason: 'The group all cannot occur more than once' node: aNode ].
	^ XSParticle on: term from: min to: max
]

{ #category : 'building' }
XSSchemaBuilder >> pathContextOf: aNode [
	"The namespaces that count in an XPath expression of aNode."

	^ aNode context
]

{ #category : 'identity constraints' }
XSSchemaBuilder >> pathFrom: aNode [

	| xpath |
	xpath := aNode literalAt: 'xpath'.
	^ [
		  aNode localName = 'selector'
			  ifTrue: [ XSPath selector: xpath in: (self pathContextOf: aNode) ]
			  ifFalse: [ XSPath field: xpath in: (self pathContextOf: aNode) ] ]
		  on: XSInvalidValue
		  do: [ :error |
				  self problem: error rule reason: error messageText node: aNode.
				  nil ]
]

{ #category : 'problems' }
XSSchemaBuilder >> problem: aRule reason: aString node: aNode [

	problems add: (XSProblem rule: aRule reason: aString node: aNode)
]

{ #category : 'redefining' }
XSSchemaBuilder >> problemOf: aGroup asRestrictionOf: anotherGroup [
	"Both are groups of elements, or both are groups of attributes."

	^ aGroup problemAsRestrictionOf: anotherGroup
]

{ #category : 'accessing' }
XSSchemaBuilder >> problems [

	^ problems
]

{ #category : 'problems' }
XSSchemaBuilder >> refuseValueFor: aRule reason: aString as: anotherRule node: aNode [
	"A value in the schema broke aRule. Report it with anotherRule, which the standard has for this place."

	self problem: (XSProblem rule: aRule standingFor: anotherRule) reason: aString node: aNode
]

{ #category : 'finding' }
XSSchemaBuilder >> reportCircular: aDefinition [

	| rules rule |
	rules := {
		         ('simpleType' -> 'st-props-correct.2').
		         ('complexType' -> 'ct-props-correct.3').
		         ('group' -> 'mg-props-correct.2').
		         ('attributeGroup' -> 'src-attribute_group.3').
		         ('element' -> 'e-props-correct.6') } asDictionary.
	rule := rules at: aDefinition node localName.
	self problem: rule reason: ('The definition of {1} needs itself' format: { aDefinition name }) node: aDefinition node
]

{ #category : 'accessing' }
XSSchemaBuilder >> simpleTypeBuilder [

	^ simpleTypeBuilder
]

{ #category : 'accessing' }
XSSchemaBuilder >> simpleTypeBuilderClass [

	^ XSSimpleTypeBuilder
]

{ #category : 'declarations' }
XSSchemaBuilder >> simpleTypeNamed: aString at: aNode [
	"Answer the simple type with this name. When there is none, note the problem and answer anySimpleType."

	| type |
	type := (self componentNamed: aString kind: 'type' at: aNode) ifNil: [ ^ self builtInTypes anySimpleType ].
	type isSimpleType ifTrue: [ ^ type ].
	self problem: 'src-resolve.1' reason: ('The type {1} is no simple type' format: { aString }) node: aNode.
	^ self builtInTypes anySimpleType
]

{ #category : 'declarations' }
XSSchemaBuilder >> simpleTypeOf: aNode [
	"Answer the type of an attribute: the one that it names, or the one in it."

	| child |
	child := aNode childNamed: 'simpleType'.
	(aNode has: 'type') ifTrue: [
			child ifNotNil: [
					self
						problem: 'src-attribute.4'
						reason: 'An attribute can have the attribute type or the child simpleType, but not both'
						node: aNode ].
			^ self simpleTypeNamed: (aNode at: 'type') at: aNode ].
	^ child ifNil: [ self builtInTypes anySimpleType ] ifNotNil: [ simpleTypeBuilder typeFrom: child named: nil ]
]

{ #category : 'particles' }
XSSchemaBuilder >> termFrom: aNode [

	aNode localName = 'element' ifTrue: [ ^ self localElementFrom: aNode ].
	aNode localName = 'any' ifTrue: [ ^ self wildcardFrom: aNode ].
	aNode localName = 'group' ifTrue: [
		^ (self componentNamed: (aNode at: 'ref') kind: 'group' at: aNode) ifNotNil: [ :definition | definition group ] ].
	^ self modelGroupFrom: aNode
]

{ #category : 'declarations' }
XSSchemaBuilder >> typeOf: anElement [
	"Answer the type of an element declaration, and build it when nobody did so before."

	| node |
	anElement type ifNotNil: [ :type | ^ type ].
	node := pendingTypes removeKey: anElement ifAbsent: [ ^ self builtInTypes anyType ].
	anElement type: ((self typeOf: anElement from: node) ifNil: [ self builtInTypes anyType ]).
	^ anElement type
]

{ #category : 'declarations' }
XSSchemaBuilder >> typeOf: anElement from: aNode [

	(aNode has: 'type') ifTrue: [ ^ self componentNamed: (aNode at: 'type') kind: 'type' at: aNode ].
	(aNode childNamed: 'simpleType') ifNotNil: [ :child | ^ simpleTypeBuilder typeFrom: child named: nil ].
	(aNode childNamed: 'complexType') ifNotNil: [ :child | ^ complexTypeBuilder typeFrom: child named: nil ].
	^ anElement head ifNotNil: [ :head | self typeOf: head ]
]

{ #category : 'accessing' }
XSSchemaBuilder >> version [

	^ XSVersion10 instance
]

{ #category : 'particles' }
XSSchemaBuilder >> wildcardFrom: aNode [

	| namespace |
	namespace := aNode at: 'namespace' ifAbsent: [ '##any' ].
	^ XSWildcard new
		  constraint: (namespace = '##any'
				   ifTrue: [ self namespaceConstraintClass any ]
				   ifFalse: [
						   namespace = '##other'
							   ifTrue: [ self namespaceConstraintClass other: aNode document targetNamespace ]
							   ifFalse: [ self namespaceConstraintClass of: (self namespacesIn: namespace at: aNode) ] ]);
		  processContents: (aNode at: 'processContents' ifAbsent: [ 'strict' ]);
		  yourself
]
