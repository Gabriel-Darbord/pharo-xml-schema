"
I am a regular expression of XML Schema, as appendix F of the second part of the standard defines it. I match a whole string, never a part of it.

	(XSRegex on: '\d{5}(-\d{4})?') matches: '59650'. ""true""

No pattern takes exponential time. I read a string once, from left to right, with an automaton whose states I make when a string first needs them. A state is a set of terms, see XSTerm. Nested counts such as ((a{1,9}){1,9}){1,9} can make such a set grow with the product of the counts. When a set passes a limit, I answer with XSRegexSpans instead, whose time depends on the length of the pattern and on the length of the string only through a polynomial.

I keep a limited number of states. Several processes can use me at the same time.
"
Class {
	#name : 'XSRegex',
	#superclass : 'Object',
	#instVars : [
		'pattern',
		'term',
		'initialState',
		'states',
		'mutex'
	],
	#category : 'XML-Schema-Regex',
	#package : 'XML-Schema',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
XSRegex class >> on: aString [
	"Answer the regular expression for the pattern aString. Signal XSInvalidRegex when the pattern does not follow the grammar."

	^ self new setPattern: aString
]

{ #category : 'accessing' }
XSRegex class >> parserClass [

	^ XSRegexParser
]

{ #category : 'private' }
XSRegex >> forgetStates [

	states := Dictionary new.
	initialState := self stateFor: (Set with: term)
]

{ #category : 'matching' }
XSRegex >> matches: aString [
	"Answer whether the whole of aString matches."

	| state |
	state := initialState.
	aString do: [ :character |
			state := state stateAfter: character asInteger.
			state isDead ifTrue: [ ^ false ].
			state isTooLarge ifTrue: [ ^ (XSRegexSpans on: aString) matches: term ] ].
	^ state isAccepting
]

{ #category : 'accessing' }
XSRegex >> pattern [

	^ pattern
]

{ #category : 'printing' }
XSRegex >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: pattern;
		nextPut: $)
]

{ #category : 'initialization' }
XSRegex >> setPattern: aString [

	pattern := aString.
	term := (self class parserClass on: aString) parse.
	mutex := Mutex new.
	self forgetStates
]

{ #category : 'accessing' }
XSRegex >> stateCount [
	"The number of states I keep at the moment."

	^ states size
]

{ #category : 'private' }
XSRegex >> stateFor: aSetOfTerms [
	"Answer the state for aSetOfTerms. It is kept when there is still room."

	^ mutex critical: [
			  states at: aSetOfTerms ifAbsent: [
					  | state |
					  state := XSRegexState for: aSetOfTerms in: self.
					  states size < self stateLimit ifTrue: [
							  state beKept.
							  states at: aSetOfTerms put: state ].
					  state ] ]
]

{ #category : 'accessing' }
XSRegex >> stateLimit [
	"The number of states I keep at most. The states after that are made again whenever they are needed."

	^ 1000
]

{ #category : 'accessing' }
XSRegex >> term [

	^ term
]

{ #category : 'accessing' }
XSRegex >> termLimit [
	"The number of terms from which a state is too large, so that a string is matched with XSRegexSpans."

	^ 200
]
