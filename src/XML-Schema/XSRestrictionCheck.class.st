"
I answer whether a particle is a valid restriction of another one. This is the rule cos-particle-restrict with its table of cases.

	(XSRestrictionCheck new check: derivedParticle against: baseParticle) ifNotNil: [ :problem | problem rule ]

The rules compare the form of the two content models. So they refuse some restrictions that accept less than their base. I do the same, since the standard asks for it.
"
Class {
	#name : 'XSRestrictionCheck',
	#superclass : 'Object',
	#instVars : [
		'simplified',
		'heads'
	],
	#category : 'XML-Schema-Checking',
	#package : 'XML-Schema',
	#tag : 'Checking'
}

{ #category : 'simplifying' }
XSRestrictionCheck >> addMember: aParticle of: aKind to: aStream [
	"Add aParticle to the particles of a group of the kind aKind. A group in it that means nothing gives its own particles."

	| member |
	member := self simplify: aParticle.
	member term isModelGroup ifFalse: [ ^ aStream nextPut: member ].
	member isWithoutMeaning ifTrue: [ ^ self ].
	(member kind = aKind and: [ member occursOnce and: [ aKind ~= 'all' ] ]) ifTrue: [ ^ aStream nextPutAll: member term particles ].
	aStream nextPut: member
]

{ #category : 'checking' }
XSRestrictionCheck >> check: aParticle against: aBase [
	"Answer an XSProblem when aParticle is no valid restriction of aBase, and nil otherwise."

	aParticle == aBase ifTrue: [ ^ nil ].
	^ self compare: (self simplify: aParticle) with: (self simplify: aBase)
]

{ #category : 'checking' }
XSRestrictionCheck >> compare: aParticle with: aBase [
	"This is the table of cases of the standard: the columns are the kinds of the base."

	| kind baseKind |
	kind := aParticle kind.
	baseKind := aBase kind.
	(aParticle isWithoutMeaning and: [ aBase isEmptiable ]) ifTrue: [ ^ nil ].
	baseKind = 'element' ifTrue: [
			^ kind = 'element'
				  ifTrue: [ self compareElement: aParticle with: aBase ]
				  ifFalse: [ self forbid: aParticle for: aBase ] ].
	baseKind = 'any' ifTrue: [ ^ self compare: aParticle withWildcard: aBase ].
	kind = 'element' ifTrue: [ ^ self compareElement: aParticle withGroup: aBase ].
	kind = baseKind ifTrue: [
			^ self recurse: aParticle with: aBase rule: (kind = 'choice'
					   ifTrue: [ 'rcase-RecurseLax' ]
					   ifFalse: [ 'rcase-Recurse' ]) ].
	kind = 'sequence' ifFalse: [ ^ self forbid: aParticle for: aBase ].
	^ baseKind = 'all'
		  ifTrue: [ self recurseUnordered: aParticle with: aBase ]
		  ifFalse: [ self mapAndSum: aParticle with: aBase ]
]

{ #category : 'cases' }
XSRestrictionCheck >> compare: aParticle withWildcard: aBase [
	"The cases NSCompat, NSSubset and NSRecurseCheckCardinality. The standard compares the range of each member of a group with the range of the wildcard too. That would forbid three elements for a wildcard that asks for three, so only the range of the whole group is compared, as the tests of W3C do."

	aParticle kind = 'element' ifTrue: [
		^ (self namespaceProblemOf: aParticle within: aBase) ifNil: [
			  self rangeProblemOf: aParticle with: aBase rule: 'rcase-NSCompat.2' ] ].
	aParticle kind = 'any' ifTrue: [
		^ (self rangeProblemOf: aParticle with: aBase rule: 'rcase-NSSubset.1') ifNil: [
			  self namespaceProblemOf: aParticle within: aBase ] ].
	(self namespaceProblemOf: aParticle within: aBase) ifNotNil: [ :problem | ^ problem ].
	^ (XSParticle
		   isRange: aParticle totalMin
		   to: aParticle totalMax
		   within: aBase min
		   to: aBase max) ifFalse: [
			  XSProblem
				  rule: 'rcase-NSRecurseCheckCardinality.2'
				  reason: ('{1} may have less or more elements than the wildcard of the base' format: { aParticle label capitalized }) ]
]

{ #category : 'cases' }
XSRestrictionCheck >> compareElement: aParticle with: aBase [
	"The case NameAndTypeOK."

	| element base rule |
	element := aParticle term.
	base := aBase term.
	rule := 'rcase-NameAndTypeOK'.
	element name = base name ifFalse: [
			^ XSProblem rule: rule , '.1' reason: ('The element {1} is not the element {2} of the base' format: {
						   element name.
						   base name }) ].
	(self rangeProblemOf: aParticle with: aBase rule: rule , '.2') ifNotNil: [ :problem | ^ problem ].
	(element isGlobal and: [ base isGlobal ]) ifTrue: [ ^ nil ].
	(element isNillable and: [ base isNillable not ]) ifTrue: [
		^ XSProblem rule: rule , '.3.2.1' reason: ('The element {1} is not nillable in the base' format: { element name }) ].
	(self hasFixedValueOf: base constraint in: element constraint) ifFalse: [
		^ XSProblem rule: rule , '.3.2.2' reason: ('The element {1} has a fixed value in the base' format: { element name }) ].
	(base identityConstraints includesAll: element identityConstraints) ifFalse: [
			^ XSProblem
				  rule: rule , '.3.2.3'
				  reason: ('The element {1} has other identity constraints than in the base' format: { element name }) ].
	(element block includesAll: base block) ifFalse: [
		^ XSProblem rule: rule , '.3.2.4' reason: ('The element {1} blocks less than in the base' format: { element name }) ].
	(element hasSameAlternativesAs: base) ifFalse: [
			^ XSProblem
				  rule: 'cos-content-act-restrict.2'
				  reason: ('The element {1} chooses its type in another way than in the base' format: { element name }) ].
	^ (element type isDerivedFrom: base type excluding: #( 'extension' )) ifFalse: [
			  XSProblem
				  rule: rule , '.3.2.5'
				  reason: ('The type of the element {1} does not derive by restriction from its type in the base' format: { element name }) ]
]

{ #category : 'cases' }
XSRestrictionCheck >> compareElement: aParticle withGroup: aBase [
	"The case RecurseAsIfGroup."

	| group |
	group := XSParticle on: (aBase term class of: { aParticle }).
	^ self recurse: group with: aBase rule: (aBase kind = 'choice'
			   ifTrue: [ 'rcase-RecurseLax' ]
			   ifFalse: [ 'rcase-Recurse' ])
]

{ #category : 'simplifying' }
XSRestrictionCheck >> expand: aParticle [
	"Answer the choice between the members of a substitution group, or aParticle itself."

	| element members |
	element := aParticle term.
	(element kind = 'element' and: [ element substitutes isNotEmpty ]) ifFalse: [ ^ aParticle ].
	members := (element declarations reject: [ :each | each isAbstract ])
		           collect: [ :each | XSParticle on: each withoutSubstitutes ]
		           as: Array.
	members do: [ :each | heads at: each put: element ].
	^ aParticle withTerm: (XSChoice of: members)
]

{ #category : 'checking' }
XSRestrictionCheck >> forbid: aParticle for: aBase [

	^ XSProblem rule: 'cos-particle-restrict.2' reason: ('{1} cannot restrict {2}' format: {
				   aParticle label capitalized.
				   aBase label })
]

{ #category : 'cases' }
XSRestrictionCheck >> hasFixedValueOf: aBaseConstraint in: aConstraint [

	(aBaseConstraint isNil or: [ aBaseConstraint isFixed not ]) ifTrue: [ ^ true ].
	^ aConstraint isNotNil and: [ aConstraint isFixed and: [ aConstraint hasSameValueAs: aBaseConstraint ] ]
]

{ #category : 'cases' }
XSRestrictionCheck >> indexAfter: anInteger in: aCollection [
	"Answer where the partner of the next particle can stand. The members of a substitution group have no order, so it can be any of them."

	| head index |
	head := heads at: (aCollection at: anInteger) ifAbsent: [ ^ anInteger + 1 ].
	index := anInteger.
	[ index > 1 and: [ (heads at: (aCollection at: index - 1) ifAbsent: [ nil ]) == head ] ] whileTrue: [ index := index - 1 ].
	^ index
]

{ #category : 'initialization' }
XSRestrictionCheck >> initialize [

	super initialize.
	simplified := IdentityDictionary new.
	heads := IdentityDictionary new
]

{ #category : 'cases' }
XSRestrictionCheck >> map: aCollection from: start to: aBaseCollection from: baseStart emptiable: aBoolean failures: failures [
	"Answer whether the particles of aCollection from start on have partners. The pairs that failed are kept, so that none is tried twice."

	start > aCollection size ifTrue: [
		^ aBoolean not or: [ (baseStart to: aBaseCollection size) allSatisfy: [ :index | (aBaseCollection at: index) isEmptiable ] ] ].
	baseStart to: aBaseCollection size do: [ :index |
			(failures includes: start @ index) ifFalse: [
					((self check: (aCollection at: start) against: (aBaseCollection at: index)) isNil and: [
							 self
								 map: aCollection
								 from: start + 1
								 to: aBaseCollection
								 from: (self indexAfter: index in: aBaseCollection)
								 emptiable: aBoolean
								 failures: failures ]) ifTrue: [ ^ true ].
					failures add: start @ index ].
			(aBoolean and: [ (aBaseCollection at: index) isEmptiable not ]) ifTrue: [ ^ false ] ].
	^ false
]

{ #category : 'cases' }
XSRestrictionCheck >> mapAndSum: aParticle with: aBase [
	"The case of a sequence that restricts a choice."

	| size |
	aParticle term particles do: [ :each |
			(aBase term particles anySatisfy: [ :base | (self check: each against: base) isNil ]) ifFalse: [
					^ XSProblem
						  rule: 'rcase-MapAndSum.1'
						  reason: ('{1} has no partner in the choice of the base' format: { each label capitalized }) ] ].
	size := aParticle term particles size.
	^ (XSParticle
		   isRange: aParticle min * size
		   to: (aParticle max ifNotNil: [ :max | max * size ])
		   within: aBase min
		   to: aBase max) ifFalse: [
		  XSProblem rule: 'rcase-MapAndSum.2' reason: 'The sequence may have less or more elements than the choice of the base' ]
]

{ #category : 'cases' }
XSRestrictionCheck >> namespaceProblemOf: aParticle within: aBase [
	"Answer a problem when aParticle has an element or a wildcard that the wildcard aBase does not cover."

	| term |
	term := aParticle term.
	term isModelGroup ifTrue: [
			term particles do: [ :each | (self namespaceProblemOf: each within: aBase) ifNotNil: [ :problem | ^ problem ] ].
			^ nil ].
	term kind = 'any' ifTrue: [ ^ self wildcardProblemOf: term within: aBase term ].
	^ (aBase term allows: term name) ifFalse: [
		  XSProblem rule: 'rcase-NSCompat.1' reason: ('The wildcard of the base does not allow the element {1}' format: { term name }) ]
]

{ #category : 'checking' }
XSRestrictionCheck >> rangeProblemOf: aParticle with: aBase rule: aRule [

	^ (aParticle hasRangeWithin: aBase min to: aBase max) ifFalse: [
			  XSProblem rule: aRule reason: ('{1} may occur less or more often than {2} of the base' format: {
						   aParticle label capitalized.
						   aBase label }) ]
]

{ #category : 'cases' }
XSRestrictionCheck >> recurse: aParticle with: aBase rule: aRule [
	"The cases Recurse and RecurseLax. Each particle needs its own one in the base, in the same order. What is left over in the base has to be emptiable, unless it is a choice."

	| failures |
	(self rangeProblemOf: aParticle with: aBase rule: aRule , '.1') ifNotNil: [ :problem | ^ problem ].
	failures := Set new.
	^ (self
		   map: aParticle term particles
		   from: 1
		   to: aBase term particles
		   from: 1
		   emptiable: aRule = 'rcase-Recurse'
		   failures: failures) ifFalse: [
			  XSProblem
				  rule: aRule , '.2'
				  reason: ('The particles of {1} do not match those of the base in their order' format: { aParticle label }) ]
]

{ #category : 'cases' }
XSRestrictionCheck >> recurseUnordered: aParticle with: aBase [
	"The case of a sequence that restricts the group all."

	| free |
	(self rangeProblemOf: aParticle with: aBase rule: 'rcase-RecurseUnordered.1') ifNotNil: [ :problem | ^ problem ].
	free := aBase term particles asOrderedCollection.
	aParticle term particles do: [ :each |
			| partner |
			partner := free detect: [ :base | (self check: each against: base) isNil ] ifNone: [
				           ^ XSProblem
					             rule: 'rcase-RecurseUnordered.2.2'
					             reason: ('{1} has no partner in the base' format: { each label capitalized }) ].
			free remove: partner ].
	^ (free allSatisfy: [ :each | each isEmptiable ]) ifFalse: [
		  XSProblem rule: 'rcase-RecurseUnordered.2.3' reason: 'A required element of the base is missing' ]
]

{ #category : 'simplifying' }
XSRestrictionCheck >> simplify: aParticle [
	"Answer aParticle without groups that mean nothing, and with a choice instead of an element that has substitutes."

	^ simplified at: aParticle ifAbsentPut: [
			  | result |
			  result := self expand: aParticle.
			  result term isModelGroup ifTrue: [
					  | members |
					  members := Array streamContents: [ :stream |
						             result term particles do: [ :each | self addMember: each of: result term kind to: stream ] ].
					  result := (members size = 1 and: [ result occursOnce ])
						            ifTrue: [ members first ]
						            ifFalse: [ result withTerm: (result term class of: members) ] ].
			  result ]
]

{ #category : 'cases' }
XSRestrictionCheck >> wildcardProblemOf: aWildcard within: aBase [

	| isUrType |
	(aWildcard constraint isSubsetOf: aBase constraint) ifFalse: [
		^ XSProblem rule: 'rcase-NSSubset.2' reason: 'The wildcard allows more namespaces than the one of the base' ].
	isUrType := aBase == XSBuiltInTypes anyType particle term particles first term.
	^ (isUrType or: [ aWildcard strength >= aBase strength ]) ifFalse: [
		  XSProblem rule: 'rcase-NSSubset.3' reason: 'The wildcard checks less than the one of the base' ]
]
