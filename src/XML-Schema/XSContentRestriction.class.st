"
I check that the content of a complex type restricts the content of its base type in version 1.1. The rule speaks about sequences of elements: the base has to accept each sequence that the type accepts, and it may not ask more of any element. So I walk through both automata together, with one name for each group of names that they treat alike.

	XSContentRestriction new builder: aBuilder; type: aType base: aBase; problem.
"
Class {
	#name : 'XSContentRestriction',
	#superclass : 'Object',
	#instVars : [
		'builder',
		'type',
		'base',
		'known',
		'waiting'
	],
	#category : 'XML-Schema-Checking',
	#package : 'XML-Schema',
	#tag : 'Checking'
}

{ #category : 'private' }
XSContentRestriction >> addNamesOf: aTerm to: aSet [

	| constraint |
	aTerm kind = 'element' ifTrue: [ ^ aTerm declarations do: [ :each | each isAbstract ifFalse: [ aSet add: each name ] ] ].
	constraint := aTerm constraint.
	constraint namespaces do: [ :each | aSet add: (XSName namespace: each localName: self otherName) ].
	aSet addAll: constraint disallowedNames.
	constraint isWithoutDefined ifTrue: [ aSet addAll: (builder namesOf: 'element') ]
]

{ #category : 'private' }
XSContentRestriction >> bindingOf: aParticle for: anXSName [
	"Answer what a content asks of an element with this name: a declaration, or one of strict, lax and skip."

	| term |
	term := aParticle term.
	term kind = 'element' ifTrue: [ ^ term declarationFor: anXSName ].
	term isSkip ifTrue: [ ^ 'skip' ].
	^ (builder definitionsOf: 'element')
		  at: anXSName
		  ifPresent: [ :definition | definition component ]
		  ifAbsent: [ term processContents ]
]

{ #category : 'accessing' }
XSContentRestriction >> builder: aBuilder [

	builder := aBuilder
]

{ #category : 'private' }
XSContentRestriction >> labelOf: aPath [

	| names rest |
	aPath ifNil: [ ^ 'at its beginning' ].
	names := OrderedCollection new.
	rest := aPath.
	[ rest isNil or: [ names size = 5 ] ] whileFalse: [
			names addFirst: (self labelOfName: rest key).
			rest := rest value ].
	rest ifNotNil: [ names addFirst: '...' ].
	^ 'after ' , (', ' join: names)
]

{ #category : 'private' }
XSContentRestriction >> labelOfName: anXSName [

	anXSName localName = self otherName ifFalse: [ ^ 'the element ' , anXSName localName ].
	^ anXSName hasNamespace
		  ifTrue: [
				  anXSName namespace = self otherName
					  ifTrue: [ 'an element of another namespace' ]
					  ifFalse: [ 'another element of the namespace ' , anXSName namespace ] ]
		  ifFalse: [ 'another element without a namespace' ]
]

{ #category : 'private' }
XSContentRestriction >> meet: aState with: aBaseState after: aPath [
	"aPath tells the names that lead here, the last one first."

	(known includes: {
			 aState key.
			 aBaseState key }) ifTrue: [ ^ self ].
	known add: {
			aState key.
			aBaseState key }.
	waiting add: {
			aState.
			aBaseState.
			aPath }
]

{ #category : 'private' }
XSContentRestriction >> otherName [
	"It stands for all names that nobody mentions. No element can have it."

	^ '*'
]

{ #category : 'accessing' }
XSContentRestriction >> pairLimit [
	"The number of pairs of states after which I stop."

	^ 10000
]

{ #category : 'accessing' }
XSContentRestriction >> problem [
	"Answer an XSProblem when the content of the type is no restriction, and nil otherwise."

	| symbols |
	(type particle == base particle and: [ type openContent == base openContent ]) ifTrue: [ ^ nil ].
	symbols := self symbols.
	known := Set new.
	waiting := OrderedCollection new.
	self meet: type contentModel start with: base contentModel start after: nil.
	[ waiting isEmpty ] whileFalse: [
			| pair |
			known size > self pairLimit ifTrue: [ ^ self problemByStructure ].
			pair := waiting removeFirst.
			(self problemOf: pair with: symbols) ifNotNil: [ :problem | ^ problem ] ].
	^ nil
]

{ #category : 'private' }
XSContentRestriction >> problemByStructure [
	"There are too many states. The table of version 1.0 compares the particles one by one, and what it accepts is a restriction. It knows nothing about open content."

	(type openContent isNil and: [
		 base openContent isNil and: [ (XSRestrictionCheck new check: type particle against: base particle) isNil ] ]) ifTrue: [ ^ nil ].
	^ XSProblem rule: XSProblem limitRule reason: ('There are more than {1} states to compare with the content of {2}' format: {
				   self pairLimit.
				   base label })
]

{ #category : 'private' }
XSContentRestriction >> problemOf: aParticle against: aBaseParticle for: anXSName [
	"The base has to ask not more of the element than the type does. The standard calls it subsumption."

	| own other |
	own := self bindingOf: aParticle for: anXSName.
	other := self bindingOf: aBaseParticle for: anXSName.
	own == other ifTrue: [ ^ nil ].
	other isString ifFalse: [
			own isString ifFalse: [ ^ self problemOfElement: own against: other ].
			^ XSProblem
				  rule: self rule
				  reason: ('A wildcard allows {1}, which the base declares with a type' format: { (self labelOfName: anXSName) }) ].
	other = 'skip' ifTrue: [ ^ nil ].
	(other = 'lax' and: [ own ~= 'skip' ]) ifTrue: [ ^ nil ].
	(other = 'strict' and: [ own = 'strict' or: [ own isString not ] ]) ifTrue: [ ^ nil ].
	^ XSProblem
		  rule: self rule
		  reason: ('A wildcard checks {1} less than the wildcard of the base' format: { (self labelOfName: anXSName) })
]

{ #category : 'private' }
XSContentRestriction >> problemOf: aPair with: aCollection [

	| state baseState path |
	state := aPair first.
	baseState := aPair second.
	path := aPair third.
	(state isComplete and: [ baseState isComplete not ]) ifTrue: [
			^ XSProblem rule: self rule reason: ('The content of {1} cannot end {2}' format: {
						   base label.
						   (self labelOf: path) }) ].
	aCollection do: [ :name |
			(state stepFor: name) ifNotNil: [ :step |
					| baseStep |
					baseStep := baseState stepFor: name.
					baseStep ifNil: [
							^ XSProblem rule: self rule reason: ('The content of {1} does not allow {2} {3}' format: {
										   base label.
										   (self labelOfName: name).
										   (self labelOf: path) }) ].
					(self problemOf: step particle against: baseStep particle for: name) ifNotNil: [ :problem | ^ problem ].
					self meet: step state with: baseStep state after: name -> path ] ].
	^ nil
]

{ #category : 'private' }
XSContentRestriction >> problemOfElement: anElement against: aBase [

	| reason |
	reason := self reasonAgainst: anElement of: aBase.
	^ reason ifNotNil: [ XSProblem rule: self rule reason: (reason format: { anElement name localName }) ]
]

{ #category : 'private' }
XSContentRestriction >> reasonAgainst: anElement of: aBase [

	(anElement isNillable and: [ aBase isNillable not ]) ifTrue: [ ^ 'The element {1} is not nillable in the base' ].
	(aBase constraint isNil or: [
			 aBase constraint isFixed not or: [
				 anElement constraint isNotNil and: [
					 anElement constraint isFixed and: [ anElement constraint hasSameValueAs: aBase constraint ] ] ] ]) ifFalse: [
		^ 'The element {1} has a fixed value in the base' ].
	(anElement identityConstraints includesAll: aBase identityConstraints) ifFalse: [
		^ 'The element {1} lacks an identity constraint of the base' ].
	(anElement block includesAll: aBase block) ifFalse: [ ^ 'The element {1} blocks less than in the base' ].
	(anElement type isDerivedFrom: aBase type excluding: #( 'extension' )) ifFalse: [
		^ 'The type of the element {1} does not derive by restriction from its type in the base' ].
	(anElement hasSameAlternativesAs: aBase) ifFalse: [ ^ 'The element {1} chooses its type in another way than in the base' ].
	^ nil
]

{ #category : 'private' }
XSContentRestriction >> rule [

	^ 'derivation-ok-restriction.2.4.2'
]

{ #category : 'private' }
XSContentRestriction >> symbols [
	"Answer one name for each group of names that both contents treat alike: the names that they mention, and one other name for each namespace."

	| result |
	result := Set new.
	result add: (XSName localName: self otherName).
	result add: (XSName namespace: self otherName localName: self otherName).
	{
		type.
		base } do: [ :each |
			each particle leavesDo: [ :leaf | self addNamesOf: leaf term to: result ].
			each openContent ifNotNil: [ :open | self addNamesOf: open wildcard to: result ] ].
	^ result
]

{ #category : 'accessing' }
XSContentRestriction >> type: aType base: aBaseType [

	type := aType.
	base := aBaseType
]
