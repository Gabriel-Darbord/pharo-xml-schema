"
I check the rules of XML Schema 1.1 for whole components. A restriction is right when it accepts only what its base type accepts, whatever its form is.
"
Class {
	#name : 'XSSchemaChecker11',
	#superclass : 'XSSchemaChecker',
	#instVars : [
		'hasAlternatives'
	],
	#category : 'XML-Schema-Checking',
	#package : 'XML-Schema',
	#tag : 'Checking'
}

{ #category : 'checking' }
XSSchemaChecker11 >> check [
	"The wildcards need the names of the elements beside them first."

	builder complexTypes do: [ :each | self resolveSiblingsOf: each key ].
	super check
]

{ #category : 'checking types' }
XSSchemaChecker11 >> check: aType against: aBaseType excluding: aCollection name: aName at: aNode [

	aBaseType ifNil: [ ^ self ].
	(aType isSubstitutableFor: aBaseType excluding: aCollection) ifFalse: [
			builder
				problem: (aCollection isEmpty
						 ifTrue: [ 'cos-ct-extends.1.6' ]
						 ifFalse: [ 'derivation-ok-restriction.4' ])
				reason: ('A type above declares {1} with another type, and {2} does not derive from it' format: {
							 aName.
							 aType label })
				node: aNode ]
]

{ #category : 'checking' }
XSSchemaChecker11 >> checkAlternativesIn: aType at: aNode [
	"Elements with the same name in one content model have the same alternatives. When a wildcard there allows the name too, the global declaration of that name has them as well."

	| known wildcards |
	(aType particle isNil or: [ self hasAlternatives not ]) ifTrue: [ ^ self ].
	known := Dictionary new.
	wildcards := OrderedCollection new.
	aType openContent ifNotNil: [ :open | wildcards add: open wildcard ].
	aType particle leavesDo: [ :leaf |
			leaf kind = 'any'
				ifTrue: [ wildcards add: leaf term ]
				ifFalse: [
						leaf term declarations do: [ :each |
								((known at: each name ifAbsentPut: [ each ]) hasSameAlternativesAs: each) ifFalse: [
									^ self reportAlternativesOf: each name at: aNode ] ] ] ].
	wildcards := wildcards reject: [ :each | each isSkip ].
	known do: [ :each |
			(wildcards anySatisfy: [ :wildcard | wildcard allows: each name ]) ifTrue: [
					(builder definitionsOf: 'element') at: each name ifPresent: [ :definition |
							(definition component isNil or: [ definition component hasSameAlternativesAs: each ]) ifFalse: [
								^ self reportAlternativesOf: each name at: aNode ] ] ] ]
]

{ #category : 'elements' }
XSSchemaChecker11 >> checkElement: anElement at: aNode [

	super checkElement: anElement at: aNode.
	anElement typeTable ifNil: [ ^ self ].
	anElement typeTable types asSet do: [ :each |
			(each isErrorType or: [ each isSubstitutableFor: anElement type excluding: anElement block ]) ifFalse: [
					builder
						problem: 'e-props-correct.7'
						reason: ('An alternative of the element {1} has {2}, which cannot stand for the declared type' format: {
									 anElement name.
									 each label })
						node: aNode ] ]
]

{ #category : 'types' }
XSSchemaChecker11 >> checkExtension: aType of: aBase at: aNode [

	super checkExtension: aType of: aBase at: aNode.
	self checkMinimumOf: aType with: aBase at: aNode.
	(aBase openContent isNil or: [ aType openContent isNil ]) ifTrue: [ ^ self ].
	(aType openContent isSuffix and: [ aBase openContent isSuffix not ]) ifTrue: [
			builder
				problem: 'cos-ct-extends.1.4.3.2.2.3'
				reason:
				('The open content of {1} can stand everywhere, so that of its extension cannot stand at the end only' format: { aBase label })
				node: aNode ].
	(aBase openContent wildcard constraint isSubsetOf: aType openContent wildcard constraint) ifFalse: [
			builder
				problem: 'cos-ct-extends.1.4.3.2.2.4'
				reason: ('The open content allows less than that of {1}' format: { aBase label })
				node: aNode ]
]

{ #category : 'checking types' }
XSSchemaChecker11 >> checkLocalTypesOf: aType excluding: aCollection at: aNode [
	"What aType declares has to fit what a type above it declares for the same name, also when a type between them does not allow the name."

	| base |
	base := aType baseType.
	aType elementTypes keysAndValuesDo: [ :name :type |
			self
				check: type
				against: (base locallyDeclaredTypeOf: name)
				excluding: aCollection
				name: name
				at: aNode ].
	aType attributeUses do: [ :use |
			self
				check: use type
				against: (base locallyDeclaredTypeOfAttribute: use name)
				excluding: aCollection
				name: use name
				at: aNode ]
]

{ #category : 'checking types' }
XSSchemaChecker11 >> checkMinimumOf: aType with: aBase at: aNode [
	"When a group all extends another one, both have the same minOccurs."

	| own |
	(aType isComplexType and: [ aBase isComplexType and: [ aBase particle isNotNil and: [ aBase particle kind = 'all' ] ] ])
		ifFalse: [ ^ self ].
	own := aType ownParticle.
	(own isNotNil and: [ own kind = 'all' and: [ own min ~= aBase particle min ] ]) ifTrue: [
			builder
				problem: 'cos-particle-extend.3.1'
				reason: ('The group all needs the same minOccurs as the one of {1}' format: { aBase label })
				node: aNode ]
]

{ #category : 'types' }
XSSchemaChecker11 >> checkParticle: aParticle at: aNode [

	aParticle term isModelGroup ifFalse: [ ^ self ].
	(self hasInnerAll: aParticle) ifTrue: [
			^ builder
				  problem: 'cos-all-limited.1.2'
				  reason: 'The group all has to be the whole content of a type, or be in another group all'
				  node: aNode ].
	self checkConsistencyOf: aParticle at: aNode.
	self note: (XSAmbiguityCheck11 on: aParticle) problem at: aNode
]

{ #category : 'types' }
XSSchemaChecker11 >> checkRestriction: aType of: aBase at: aNode [

	super checkRestriction: aType of: aBase at: aNode.
	aBase isSimpleType ifFalse: [ aType attributeUses do: [ :each | self note: (self problemOf: each in: aBase) at: aNode ] ]
]

{ #category : 'checking types' }
XSSchemaChecker11 >> checkTwoStepsOf: aType at: aNode [
	"The rule cos-ct-extends.1.5: it has to be possible to come to aType in two steps, an extension and then a restriction. So put all extensions together, and compare."

	| whole |
	whole := builder complexTypeBuilder extensionFor: aType.
	(self problemOf: aType as: whole) ifNotNil: [ :problem |
			builder
				problem: 'cos-ct-extends.1.5'
				reason: ('A restriction above has removed something that this extension adds in another way. {1}' format: { problem reason })
				node: aNode ]
]

{ #category : 'types' }
XSSchemaChecker11 >> checkType: aType at: aNode [

	| base excluded |
	super checkType: aType at: aNode.
	self checkAlternativesIn: aType at: aNode.
	base := aType baseType.
	(base isSimpleType or: [ base isAnyType ]) ifTrue: [ ^ self ].
	excluded := aType derivation = 'extension'
		            ifTrue: [ #(  ) ]
		            ifFalse: [ #( 'extension' ) ].
	self checkLocalTypesOf: aType excluding: excluded at: aNode.
	(aType derivation = 'extension' and: [ self hasRestrictionAbove: aType ]) ifTrue: [ self checkTwoStepsOf: aType at: aNode ]
]

{ #category : 'types' }
XSSchemaChecker11 >> contentProblemOf: aType with: aBase [
	"The clause 2 of derivation-ok-restriction."

	aType hasSimpleContent ifTrue: [ ^ super contentProblemOf: aType with: aBase ].
	aType particle ifNil: [
			^ (aBase hasEmptyContent or: [ aBase particle isNotNil and: [ aBase particle isEmptiable ] ]) ifFalse: [
				  XSProblem rule: 'derivation-ok-restriction.2.3.2' reason: ('The content of {1} cannot be empty' format: { aBase label }) ] ].
	aBase particle ifNil: [
			^ XSProblem
				  rule: 'derivation-ok-restriction.2.4.1'
				  reason: ('The content of {1} has no elements that could be restricted' format: { aBase label }) ].
	(aType isMixed and: [ aBase isMixed not ]) ifTrue: [
		^ XSProblem rule: 'derivation-ok-restriction.2.4.1' reason: ('The content of {1} is not mixed' format: { aBase label }) ].
	^ (XSContentRestriction new
		   builder: builder;
		   type: aType base: aBase;
		   yourself) problem
]

{ #category : 'checking' }
XSSchemaChecker11 >> hasAlternatives [

	^ hasAlternatives ifNil: [ hasAlternatives := builder elements anySatisfy: [ :each | each key typeTable isNotNil ] ]
]

{ #category : 'checking types' }
XSSchemaChecker11 >> hasRestrictionAbove: aType [
	"Answer whether aType extends a type that is itself made by a restriction of another one than anyType."

	| type |
	type := aType baseType.
	[ type isComplexType and: [ type baseType isAnyType not ] ] whileTrue: [
			type derivation = 'restriction' ifTrue: [ ^ true ].
			type := type baseType ].
	^ false
]

{ #category : 'checking' }
XSSchemaChecker11 >> hasSiblingWildcard: aType [

	(aType openContent isNotNil and: [ aType openContent wildcard constraint isWithoutSiblings ]) ifTrue: [ ^ true ].
	aType particle leavesDo: [ :leaf | (leaf kind = 'any' and: [ leaf term constraint isWithoutSiblings ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'checking attributes' }
XSSchemaChecker11 >> problemOf: aUse againstWildcardOf: aBase [
	"A wildcard of the base checks the attribute with the global declaration."

	| wildcard declaration |
	wildcard := aBase attributeWildcard.
	(wildcard isNil or: [ wildcard isSkip or: [ (wildcard allows: aUse name) not ] ]) ifTrue: [ ^ nil ].
	declaration := ((builder definitionsOf: 'attribute') at: aUse name ifAbsent: [ ^ nil ]) component.
	declaration ifNil: [ ^ nil ].
	((aUse type isDerivedFrom: declaration type excluding: #(  )) and: [ aUse isInheritable = declaration isInheritable ]) ifTrue: [
		^ nil ].
	^ XSProblem
		  rule: 'derivation-ok-restriction.3'
		  reason:
		  ('The wildcard of the base allows the attribute {1} only as its global declaration describes it' format: { aUse name })
]

{ #category : 'checking types' }
XSSchemaChecker11 >> problemOf: aType as: aBase [

	^ (aType attributes problemAsRestrictionOf: aBase attributes) ifNil: [
		  aType hasSimpleContent = aBase hasSimpleContent ifTrue: [ self contentProblemOf: aType with: aBase ] ]
]

{ #category : 'checking attributes' }
XSSchemaChecker11 >> problemOf: aUse in: aBase [
	"What version 1.1 asks of an attribute besides the rules of version 1.0."

	| other |
	other := aBase attributeUses at: aUse name ifAbsent: [ ^ self problemOf: aUse againstWildcardOf: aBase ].
	^ other isInheritable = aUse isInheritable ifFalse: [
			  XSProblem
				  rule: 'derivation-ok-restriction.3'
				  reason: ('The attribute {1} has another value for inheritable than in the base' format: { aUse name }) ]
]

{ #category : 'checking' }
XSSchemaChecker11 >> reportAlternativesOf: anXSName at: aNode [

	builder
		problem: 'cos-element-consistent'
		reason: ('The element {1} can have two declarations here, and they choose the type in different ways' format: { anXSName })
		node: aNode
]

{ #category : 'checking' }
XSSchemaChecker11 >> resolve: aParticle with: aSet [

	aParticle kind = 'element' ifTrue: [ ^ aParticle ].
	aParticle kind = 'any' ifTrue: [ ^ aParticle withTerm: (aParticle term withSiblings: aSet) ].
	^ aParticle withTerm: (aParticle term class of: (aParticle term particles collect: [ :each | self resolve: each with: aSet ]))
]

{ #category : 'checking' }
XSSchemaChecker11 >> resolveSiblingsOf: aType [
	"A wildcard with ##definedSibling means another set of names in each content model."

	| names |
	aType particle ifNil: [ ^ self ].
	(self hasSiblingWildcard: aType) ifFalse: [ ^ self ].
	names := Set new.
	aType particle leavesDo: [ :leaf | leaf kind = 'element' ifTrue: [ names addAll: leaf term names ] ].
	aType particle: (self resolve: aType particle with: names).
	aType openContent ifNotNil: [ :open | aType openContent: (open withWildcard: (open wildcard withSiblings: names)) ]
]
