"
I am a state of an XSContentModel: what can follow in the content of an element.

A step from me is an XSContentStep. I remember the steps for the names that I met.
"
Class {
	#name : 'XSContentState',
	#superclass : 'Object',
	#instVars : [
		'model',
		'terms',
		'isComplete',
		'isKept',
		'next',
		'steps'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'instance creation' }
XSContentState class >> for: aSetOfTerms in: aModel [

	^ self new setTerms: aSetOfTerms model: aModel
]

{ #category : 'initialization' }
XSContentState >> beKept [
	"I stay in the table of my model, so that other states can point to me."

	isKept := true
]

{ #category : 'accessing' }
XSContentState >> expected [
	"The particles that can come next."

	^ (self next collect: [ :each | each key ] as: OrderedCollection) removeDuplicates
]

{ #category : 'private' }
XSContentState >> findStepFor: anXSName [
	"The rule cos-nonambig says that a name leads to one particle only. The particle can stand in several terms, because of counts."

	| step |
	step := (self particleFor: anXSName) ifNotNil: [ :found | self stepBy: found ].
	(isKept and: [ step isNil or: [ step state isKept ] ]) ifTrue: [ self remember: step for: anXSName ].
	^ step
]

{ #category : 'testing' }
XSContentState >> isComplete [
	"Answer whether the content may end here."

	^ isComplete
]

{ #category : 'testing' }
XSContentState >> isKept [

	^ isKept
]

{ #category : 'accessing' }
XSContentState >> key [
	"What tells me from the other states of my model."

	^ terms
]

{ #category : 'accessing' }
XSContentState >> next [
	"The particles that can come next, each one with the term for what follows it."

	^ next ifNil: [
			  next := Array streamContents: [ :stream |
				          terms do: [ :term | term linearFormDo: [ :leaf :rest | stream nextPut: leaf symbol -> rest ] ] ] ]
]

{ #category : 'private' }
XSContentState >> particleFor: anXSName [
	"Answer the particle that an element with this name belongs to, or nil."

	^ (self next detect: [ :each | each key term allows: anXSName ] ifNone: [ ^ nil ]) key
]

{ #category : 'recovering' }
XSContentState >> recoveryLimit [

	^ 30
]

{ #category : 'private' }
XSContentState >> remember: aStep for: anXSName [
	"The dictionary is replaced and not changed, because another process may be reading it."

	steps size < 256 ifTrue: [
			steps := steps copy
				         at: anXSName put: aStep;
				         yourself ]
]

{ #category : 'initialization' }
XSContentState >> setTerms: aSet model: aModel [

	terms := aSet.
	model := aModel.
	isComplete := aSet anySatisfy: [ :each | each isNullable ].
	isKept := false.
	steps := Dictionary new
]

{ #category : 'private' }
XSContentState >> stepBy: aParticle [

	| rest |
	rest := Set new.
	self next do: [ :each | each key == aParticle ifTrue: [ rest add: each value ] ].
	^ XSContentStep new
		  particle: aParticle;
		  state: (model stateFor: (self withoutSubsumed: rest));
		  yourself
]

{ #category : 'accessing' }
XSContentState >> stepFor: anXSName [
	"Answer the step for an element with this name, or nil when it may not stand here."

	^ steps at: anXSName ifAbsent: [ self findStepFor: anXSName ]
]

{ #category : 'recovering' }
XSContentState >> stepOverMissingFor: anXSName [
	"Answer the next step for an element with this name when some elements before it are missing, or nil. Only the near states are searched."

	| known waiting |
	known := Set with: self.
	waiting := OrderedCollection with: self.
	[ waiting isEmpty or: [ known size > self recoveryLimit ] ] whileFalse: [
			| state |
			state := waiting removeFirst.
			state expected do: [ :each |
					| following |
					following := (state stepBy: each) state.
					(known includes: following) ifFalse: [
							(following stepFor: anXSName) ifNotNil: [ :step | ^ step ].
							known add: following.
							waiting add: following ] ] ].
	^ nil
]

{ #category : 'private' }
XSContentState >> withoutSubsumed: aSetOfTerms [
	"Leave out the terms that accept nothing more than another one does."

	(aSetOfTerms size between: 2 and: 400) ifFalse: [ ^ aSetOfTerms ].
	^ aSetOfTerms reject: [ :each | aSetOfTerms anySatisfy: [ :other | other ~~ each and: [ other subsumes: each ] ] ]
]
