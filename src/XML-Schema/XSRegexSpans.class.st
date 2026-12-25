"
I match one string against a term with a time that is polynomial in both, whatever the counts of the term are.

For a term and a start position I compute the set of positions where a match can end, as an integer with one bit for each position. I compute it once and keep it. A count is halved until it is small, so a{1000} asks for a{500} twice, and only the first time costs something.

XSRegex uses me for the rare patterns whose automaton would have too many terms in one state.

	(XSRegexSpans on: 'aaaa') matches: (XSRegex on: '(a{1,2}){2}') term. ""true""
"
Class {
	#name : 'XSRegexSpans',
	#superclass : 'Object',
	#instVars : [
		'string',
		'memory'
	],
	#category : 'XML-Schema-Regex',
	#package : 'XML-Schema',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
XSRegexSpans class >> on: aString [

	^ self new setString: aString
]

{ #category : 'matching' }
XSRegexSpans >> closureOf: aTerm from: start [
	"Answer the positions that any number of repetitions of aTerm can reach from start."

	| reached open |
	reached := open := 1 << start.
	[ open = 0 ] whileFalse: [
			| next |
			next := 0.
			self positionsIn: open do: [ :position | next := next bitOr: (self endsOf: aTerm from: position) ].
			open := next bitClear: reached.
			reached := reached bitOr: next ].
	^ reached
]

{ #category : 'accessing' }
XSRegexSpans >> codeAfter: aPosition [
	"Answer the code of the character after aPosition, or nil at the end."

	^ aPosition < string size ifTrue: [ (string at: aPosition + 1) asInteger ]
]

{ #category : 'matching' }
XSRegexSpans >> endsOf: aTerm from: start [
	"Answer the positions where aTerm can end when it begins at start, as an integer with one bit for each. A position is the number of characters before it."

	| row |
	row := memory at: aTerm ifAbsentPut: [ Array new: string size + 1 ].
	^ (row at: start + 1) ifNil: [ row at: start + 1 put: (aTerm endsFrom: start in: self) ]
]

{ #category : 'matching' }
XSRegexSpans >> matches: aTerm [

	^ ((self endsOf: aTerm from: 0) bitAnd: 1 << string size) ~= 0
]

{ #category : 'enumerating' }
XSRegexSpans >> positionsIn: anInteger do: aBlock [

	| rest base |
	rest := anInteger.
	base := 0.
	[ rest = 0 ] whileFalse: [
			| low |
			low := rest bitAnd: 16rFFFFFFFFFFFFFF.
			[ low = 0 ] whileFalse: [
					aBlock value: base + low lowBit - 1.
					low := low bitAnd: low - 1 ].
			rest := rest >> 56.
			base := base + 56 ]
]

{ #category : 'initialization' }
XSRegexSpans >> setString: aString [

	string := aString.
	memory := Dictionary new
]
