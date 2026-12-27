"
I am a named group of attribute uses, with a wildcard perhaps. Complex types take over all that I hold.
"
Class {
	#name : 'XSAttributeGroup',
	#superclass : 'Object',
	#instVars : [
		'name',
		'uses',
		'wildcard'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'initialization' }
XSAttributeGroup >> initialize [

	super initialize.
	uses := OrderedDictionary new
]

{ #category : 'testing' }
XSAttributeGroup >> isModelGroupDefinition [

	^ false
]

{ #category : 'accessing' }
XSAttributeGroup >> name [

	^ name
]

{ #category : 'accessing' }
XSAttributeGroup >> name: anObject [

	name := anObject
]

{ #category : 'checking' }
XSAttributeGroup >> problemAsRestrictionOf: aGroup [
	"Answer the problem that keeps me from being a restriction of aGroup, or nil. The rules are the clauses 2 to 4 of derivation-ok-restriction."

	aGroup uses do: [ :base |
			(base isRequired and: [ (uses at: base name ifAbsent: [ nil ]) isNil or: [ (uses at: base name) isRequired not ] ]) ifTrue: [
				^ XSProblem rule: 'derivation-ok-restriction.3' reason: ('The attribute {1} is required in the base' format: { base name }) ] ].
	uses do: [ :use | (self problemOf: use against: aGroup) ifNotNil: [ :problem | ^ problem ] ].
	wildcard ifNil: [ ^ nil ].
	(aGroup wildcard isNotNil and: [ wildcard constraint isSubsetOf: aGroup wildcard constraint ]) ifFalse: [
		^ XSProblem rule: 'derivation-ok-restriction.4.2' reason: 'The wildcard allows more attributes than the base' ].
	^ wildcard strength < aGroup wildcard strength ifTrue: [
		  XSProblem rule: 'derivation-ok-restriction.4.3' reason: 'The wildcard checks less than the one of the base' ]
]

{ #category : 'checking' }
XSAttributeGroup >> problemOf: aUse against: aGroup [

	| base fixed |
	base := aGroup uses at: aUse name ifAbsent: [
			        ^ (aGroup wildcard isNotNil and: [ aGroup wildcard allows: aUse name ]) ifFalse: [
				          XSProblem rule: 'derivation-ok-restriction.2.2' reason: ('The base allows no attribute {1}' format: { aUse name }) ] ].
	base == aUse ifTrue: [ ^ nil ].
	(aUse type isDerivedFrom: base type excluding: #(  )) ifFalse: [
			^ XSProblem
				  rule: 'derivation-ok-restriction.2.1.2'
				  reason: ('The type of the attribute {1} does not derive from its type in the base' format: { aUse name }) ].
	fixed := base constraint.
	(fixed isNil or: [
		 fixed isFixed not or: [ aUse constraint isNotNil and: [ aUse constraint isFixed and: [ aUse constraint hasSameValueAs: fixed ] ] ] ])
		ifTrue: [ ^ nil ].
	^ XSProblem
		  rule: 'derivation-ok-restriction.2.1.3'
		  reason: ('The attribute {1} has a fixed value in the base' format: { aUse name })
]

{ #category : 'accessing' }
XSAttributeGroup >> uses [

	^ uses
]

{ #category : 'accessing' }
XSAttributeGroup >> uses: anObject [

	uses := anObject
]

{ #category : 'accessing' }
XSAttributeGroup >> wildcard [

	^ wildcard
]

{ #category : 'accessing' }
XSAttributeGroup >> wildcard: anObject [

	wildcard := anObject
]
