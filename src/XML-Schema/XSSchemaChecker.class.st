"
I check the rules for whole components, when all of them are built: that types derive from their base types as the standard allows, that content models are not ambiguous, and that default values are valid.
"
Class {
	#name : 'XSSchemaChecker',
	#superclass : 'Object',
	#instVars : [
		'builder'
	],
	#category : 'XML-Schema-Checking',
	#package : 'XML-Schema',
	#tag : 'Checking'
}

{ #category : 'accessing' }
XSSchemaChecker >> builder: anObject [

	builder := anObject
]

{ #category : 'checking' }
XSSchemaChecker >> check [
	"The elements come first, because their fixed values are compared when types are."

	builder elements do: [ :each | self checkElement: each key at: each value ].
	builder complexTypes do: [ :each | self checkType: each key at: each value ]
]

{ #category : 'elements' }
XSSchemaChecker >> check: aConstraint of: anElement at: aNode [
	"Check the default or fixed value, and give it its typed value."

	| type |
	type := anElement type simpleContent.
	type ifNil: [
			anElement type variety = 'mixed' ifFalse: [
				^ builder problem: 'cos-valid-default.2.1' reason: 'Only an element with text can have a default or fixed value' node: aNode ].
			anElement type particle isEmptiable ifFalse: [
					builder
						problem: 'cos-valid-default.2.2.2'
						reason: 'An element with a default or fixed value has to allow an empty content'
						node: aNode ].
			^ self ].
	(builder forbidsManyIdentifiers and: [ type isDerivedFromID ]) ifTrue: [
		builder problem: 'e-props-correct.5' reason: 'An element of the type ID cannot have a default or fixed value' node: aNode ].
	aConstraint value: (type typedValueFrom: aConstraint lexical in: aNode context ifInvalid: [ :rule :reason |
				 builder
					 refuseValueFor: rule
					 reason: reason
					 as: 'e-props-correct.2'
					 node: aNode.
				 nil ])
]

{ #category : 'types' }
XSSchemaChecker >> checkConsistencyOf: aParticle at: aNode [
	"Elements with the same name in one content model need the same type."

	| types |
	types := Dictionary new.
	aParticle leavesDo: [ :leaf |
			leaf kind = 'element' ifTrue: [
					leaf term declarations do: [ :each |
							(types at: each name ifAbsentPut: [ each type ]) == each type ifFalse: [
									^ builder
										  problem: 'cos-element-consistent'
										  reason: ('The element {1} has two different types in one content model' format: { each name })
										  node: aNode ] ] ] ]
]

{ #category : 'elements' }
XSSchemaChecker >> checkElement: anElement at: aNode [

	anElement type isSimpleType ifTrue: [ builder checkUseOf: anElement type at: aNode ].
	anElement constraint ifNotNil: [ :constraint | self check: constraint of: anElement at: aNode ].
	anElement heads do: [ :head |
			(anElement type isDerivedFrom: head type excluding: head final) ifFalse: [
					builder
						problem: 'e-props-correct.4'
						reason: ('The type of {1} does not derive from the type of {2} as the substitution group needs it' format: {
									 anElement name.
									 head name })
						node: aNode ] ]
]

{ #category : 'types' }
XSSchemaChecker >> checkExtension: aType of: aBase at: aNode [

	(aBase final includes: 'extension') ifTrue: [
			builder
				problem: (aBase isSimpleType
						 ifTrue: [ 'cos-ct-extends.2.2' ]
						 ifFalse: [ 'cos-ct-extends.1.1' ])
				reason: ('The definition of {1} forbids an extension' format: { aBase label })
				node: aNode ].
	aBase isSimpleType ifTrue: [ builder checkUseOf: aBase at: aNode ].
	aType hasSimpleContent ifTrue: [ ^ self ].
	aBase hasSimpleContent ifTrue: [
			^ builder
				  problem: 'cos-ct-extends.1.4'
				  reason: ('The content of {1} is simple, so an extension cannot add elements' format: { aBase label })
				  node: aNode ].
	aBase particle ifNil: [ ^ self ].
	aType isMixed = aBase isMixed ifFalse: [
			builder
				problem: 'cos-ct-extends.1.4.3.2.2.1'
				reason: ('The content of an extension has to be mixed exactly when that of {1} is' format: { aBase label })
				node: aNode ]
]

{ #category : 'types' }
XSSchemaChecker >> checkParticle: aParticle at: aNode [

	aParticle term isModelGroup ifFalse: [ ^ self ].
	(self hasInnerAll: aParticle) ifTrue: [
		^ builder problem: 'cos-all-limited.1.2' reason: 'The group all has to be the whole content of a type' node: aNode ].
	self checkConsistencyOf: aParticle at: aNode.
	self note: (XSAmbiguityCheck on: aParticle) problem at: aNode
]

{ #category : 'types' }
XSSchemaChecker >> checkRestriction: aType of: aBase at: aNode [

	aBase isSimpleType ifTrue: [
		^ builder problem: 'ct-props-correct.2' reason: 'A complex type cannot restrict a simple type' node: aNode ].
	(aBase final includes: 'restriction') ifTrue: [
			builder
				problem: 'derivation-ok-restriction.1'
				reason: ('The definition of {1} forbids a restriction' format: { aBase label })
				node: aNode ].
	self note: (aType attributes problemAsRestrictionOf: aBase attributes) at: aNode.
	self note: (self contentProblemOf: aType with: aBase) at: aNode
]

{ #category : 'types' }
XSSchemaChecker >> checkType: aType at: aNode [

	| base |
	base := aType baseType.
	aType derivation = 'extension'
		ifTrue: [ self checkExtension: aType of: base at: aNode ]
		ifFalse: [ base isAnyType ifFalse: [ self checkRestriction: aType of: base at: aNode ] ].
	(builder forbidsManyIdentifiers and: [ (aType attributeUses values count: [ :each | each type isDerivedFromID ]) > 1 ]) ifTrue: [
		builder problem: 'ct-props-correct.5' reason: 'Two attributes have the type ID' node: aNode ].
	aType particle ifNotNil: [ :particle | self checkParticle: particle at: aNode ]
]

{ #category : 'types' }
XSSchemaChecker >> contentProblemOf: aType with: aBase [
	"The clause 5 of derivation-ok-restriction."

	aType hasSimpleContent ifTrue: [
			aBase hasSimpleContent ifFalse: [ ^ nil ].
			^ (aType simpleContent isDerivedFrom: aBase simpleContent excluding: #(  )) ifFalse: [
					  XSProblem
						  rule: 'derivation-ok-restriction.5.2.2.1'
						  reason: ('The type of the content does not derive from the one of {1}' format: { aBase label }) ] ].
	aType particle ifNil: [
			^ (aBase hasEmptyContent or: [ aBase particle isNotNil and: [ aBase particle isEmptiable ] ]) ifFalse: [
				  XSProblem rule: 'derivation-ok-restriction.5.3.2' reason: ('The content of {1} cannot be empty' format: { aBase label }) ] ].
	(aType isMixed and: [ aBase isMixed not ]) ifTrue: [
		^ XSProblem rule: 'derivation-ok-restriction.5.4.1.2' reason: ('The content of {1} is not mixed' format: { aBase label }) ].
	aBase hasSimpleContent ifTrue: [
		^ XSProblem rule: 'derivation-ok-restriction.5' reason: ('The content of {1} is simple' format: { aBase label }) ].
	^ XSRestrictionCheck new check: aType particle against: (aBase particle ifNil: [ XSParticle on: XSSequence new ])
]

{ #category : 'types' }
XSSchemaChecker >> hasInnerAll: aParticle [

	aParticle term isModelGroup ifFalse: [ ^ false ].
	^ aParticle term particles anySatisfy: [ :each | each kind = 'all' or: [ self hasInnerAll: each ] ]
]

{ #category : 'private' }
XSSchemaChecker >> note: aProblem at: aNode [
	"Take over a problem that knows no place. Do nothing with nil."

	aProblem ifNotNil: [ builder problem: aProblem rule reason: aProblem reason node: aNode ]
]
