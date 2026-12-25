"
I look for a content model in which the next element could match two particles, which the rule cos-nonambig forbids.

I walk through the states of the automaton. The counts of particles are replaced by small ones first: two rounds show all that can follow each other, so that a maxOccurs of a million costs nothing.
"
Class {
	#name : 'XSAmbiguityCheck',
	#superclass : 'Object',
	#instVars : [
		'particle'
	],
	#category : 'XML-Schema-Checking',
	#package : 'XML-Schema',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
XSAmbiguityCheck class >> on: aParticle [

	^ self new
		  particle: aParticle;
		  yourself
]

{ #category : 'private' }
XSAmbiguityCheck >> nextOf: aCollection [
	"Answer the leaves that can come next, each with the terms that follow it."

	| next |
	next := IdentityDictionary new.
	aCollection do: [ :term | term linearFormDo: [ :leaf :rest | (next at: leaf ifAbsentPut: [ Set new ]) add: rest ] ].
	^ next
]

{ #category : 'initialization' }
XSAmbiguityCheck >> particle: aParticle [

	particle := aParticle
]

{ #category : 'checking' }
XSAmbiguityCheck >> problem [
	"Answer an XSProblem when my particle is ambiguous, and nil otherwise."

	| known waiting |
	particle kind = 'all' ifTrue: [ ^ self problemAmong: (particle term particles collect: [ :each | XSLeafTerm on: each ]) ].
	known := Set new.
	waiting := OrderedCollection with: { (particle asTermWithSmallCounts: true) } asSet.
	[ waiting isEmpty or: [ known size > self stateLimit ] ] whileFalse: [
			| state next |
			state := waiting removeFirst.
			(known includes: state) ifFalse: [
					known add: state.
					next := self nextOf: state.
					(self problemAmong: next keys) ifNotNil: [ :problem | ^ problem ].
					waiting addAll: next values ] ].
	^ nil
]

{ #category : 'private' }
XSAmbiguityCheck >> problemAmong: aCollection [
	"Answer a problem when two of the leaves allow the same element."

	| names wildcards |
	names := Set new.
	wildcards := OrderedCollection new.
	aCollection do: [ :leaf |
			| term |
			term := leaf symbol term.
			term kind = 'any'
				ifTrue: [ wildcards add: term ]
				ifFalse: [
						term names do: [ :name |
								(names includes: name) ifTrue: [ ^ self problemWith: name ].
								names add: name ] ] ].
	wildcards withIndexDo: [ :each :index |
			names do: [ :name | (each allows: name) ifTrue: [ ^ self problemWith: name ] ].
			wildcards from: index + 1 to: wildcards size do: [ :other |
					(each constraint overlaps: other constraint) ifTrue: [
						^ XSProblem rule: 'cos-nonambig' reason: 'Two wildcards allow the same element at one place' ] ] ].
	^ nil
]

{ #category : 'private' }
XSAmbiguityCheck >> problemWith: anXSName [

	^ XSProblem rule: 'cos-nonambig' reason: ('Two particles allow the element {1} at one place' format: { anXSName })
]

{ #category : 'accessing' }
XSAmbiguityCheck >> stateLimit [
	"The number of states after which I stop to look. A content model of real schemas has some hundreds."

	^ 5000
]
