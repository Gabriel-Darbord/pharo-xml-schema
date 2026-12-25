"
I am a state of the automaton of an XSRegex: the set of terms that the rest of the string may match.

I remember the state that follows for each character I saw. The table for characters below 128 is an array that is filled in place. The table for the others is replaced and never changed, so that several processes can read it.
"
Class {
	#name : 'XSRegexState',
	#superclass : 'Object',
	#instVars : [
		'regex',
		'terms',
		'linearForm',
		'accepting',
		'low',
		'high',
		'kept'
	],
	#category : 'XML-Schema-Regex',
	#package : 'XML-Schema',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
XSRegexState class >> for: aSetOfTerms in: aRegex [

	^ self new setTerms: aSetOfTerms regex: aRegex
]

{ #category : 'accessing' }
XSRegexState >> beKept [
	"I stay in the table of my regular expression, so that other states can point to me."

	kept := true
]

{ #category : 'private' }
XSRegexState >> findStateAfter: aCode [

	| next state |
	next := Set new.
	self linearForm do: [ :each | (each key includesCode: aCode) ifTrue: [ next add: each value ] ].
	state := regex stateFor: (self withoutSubsumed: next).
	(kept and: [ state isKept ]) ifTrue: [ self remember: state after: aCode ].
	^ state
]

{ #category : 'testing' }
XSRegexState >> isAccepting [

	^ accepting
]

{ #category : 'testing' }
XSRegexState >> isDead [

	^ terms isEmpty
]

{ #category : 'testing' }
XSRegexState >> isKept [

	^ kept
]

{ #category : 'testing' }
XSRegexState >> isTooLarge [

	^ terms size > regex termLimit
]

{ #category : 'accessing' }
XSRegexState >> linearForm [

	^ linearForm ifNil: [
			  linearForm := Array streamContents: [ :stream |
				                terms do: [ :term | term linearFormDo: [ :leaf :next | stream nextPut: leaf symbol -> next ] ] ] ]
]

{ #category : 'private' }
XSRegexState >> remember: aState after: aCode [
	"The dictionary is replaced and not changed, because another process may be reading it."

	aCode < 128 ifTrue: [ ^ low at: aCode + 1 put: aState ].
	high size < 256 ifTrue: [
			high := high copy
				        at: aCode put: aState;
				        yourself ]
]

{ #category : 'initialization' }
XSRegexState >> setTerms: aSetOfTerms regex: aRegex [

	regex := aRegex.
	terms := aSetOfTerms.
	accepting := aSetOfTerms anySatisfy: [ :each | each isNullable ].
	kept := false.
	low := Array new: 128.
	high := Dictionary new
]

{ #category : 'matching' }
XSRegexState >> stateAfter: aCode [

	^ aCode < 128
		  ifTrue: [ (low at: aCode + 1) ifNil: [ self findStateAfter: aCode ] ]
		  ifFalse: [ high at: aCode ifAbsent: [ self findStateAfter: aCode ] ]
]

{ #category : 'accessing' }
XSRegexState >> terms [

	^ terms
]

{ #category : 'private' }
XSRegexState >> withoutSubsumed: aSetOfTerms [
	"Leave out the terms that accept nothing more than another one does. Counts make such terms: a{0,3} is of no use next to a{0,4}."

	(aSetOfTerms size < 2 or: [ aSetOfTerms size > (regex termLimit * 2) ]) ifTrue: [ ^ aSetOfTerms ].
	^ aSetOfTerms reject: [ :each | aSetOfTerms anySatisfy: [ :other | other ~~ each and: [ other subsumes: each ] ] ]
]
