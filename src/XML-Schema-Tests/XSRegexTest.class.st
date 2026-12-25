"
I test XSRegex, its parser, and the two ways it matches against each other.
"
Class {
	#name : 'XSRegexTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Regex',
	#package : 'XML-Schema-Tests',
	#tag : 'Regex'
}

{ #category : 'asserting' }
XSRegexTest >> assert: aPattern matches: aCollection butNot: anotherCollection [

	| regex |
	regex := XSRegex on: aPattern.
	aCollection do: [ :each |
			self
				assert: (regex matches: each)
				description: (String streamContents: [ :stream | stream << aPattern << ' has to match ' << each ]) ].
	anotherCollection do: [ :each |
		self deny: (regex matches: each) description: (String streamContents: [ :stream | stream << aPattern << ' matches ' << each ]) ].
	aCollection , anotherCollection do: [ :each |
		self assert: ((XSRegexSpans on: each) matches: regex term) equals: (aCollection includes: each) ]
]

{ #category : 'asserting' }
XSRegexTest >> assertInvalid: aPattern at: aPosition [

	self
		should: [ XSRegex on: aPattern ]
		raise: XSInvalidRegex
		withExceptionDo: [ :error | self assert: error position equals: aPosition ]
]

{ #category : 'private' }
XSRegexTest >> randomPatternOfDepth: anInteger with: aRandom [

	| part choice |
	anInteger = 0 ifTrue: [ ^ #( 'a' 'b' 'c' '[ab]' '.' ) atRandom: aRandom ].
	part := [ self randomPatternOfDepth: anInteger - 1 with: aRandom ].
	choice := aRandom nextInteger: 6.
	choice = 1 ifTrue: [ ^ String streamContents: [ :stream | stream << '(' << part value << '|' << part value << ')' ] ].
	choice = 2 ifTrue: [ ^ part value , part value ].
	choice = 3 ifTrue: [
		^ String streamContents: [ :stream | stream << '(' << part value << ')' << (#( '*' '+' '?' ) atRandom: aRandom) ] ].
	choice = 4 ifTrue: [
			^ String streamContents: [ :stream |
					  | min |
					  min := (aRandom nextInteger: 4) - 1.
					  stream << '(' << part value << '){'.
					  stream
						  print: min;
						  << ',';
						  print: min + (aRandom nextInteger: 3) - 1;
						  << '}' ] ].
	^ part value
]

{ #category : 'tests' }
XSRegexTest >> testAlternatives [

	self assert: 'a|bc|' matches: #( 'a' 'bc' '' ) butNot: #( 'b' 'abc' 'c' )
]

{ #category : 'tests' }
XSRegexTest >> testAnchoredAtBothEnds [

	self assert: 'bc' matches: #( 'bc' ) butNot: #( 'abc' 'bcd' '' ).
	self assert: '^a$' matches: #( '^a$' ) butNot: #( 'a' )
]

{ #category : 'tests' }
XSRegexTest >> testBlocks [

	self assert: '\p{IsBasicLatin}+' matches: #( 'abc' ) butNot: { 16r3B1 asCharacter asString }.
	self assert: '\P{IsBasicLatin}+' matches: { 16r3B1 asCharacter asString } butNot: #( 'abc' ).
	self assertInvalid: '\p{IsKlingon}' at: 4
]

{ #category : 'tests' }
XSRegexTest >> testCategories [

	self assert: '\p{Lu}\p{L}\p{Nd}' matches: #( 'Ab1' ) butNot: #( 'ab1' 'A11' ).
	self assert: '\P{L}+' matches: #( '12-' ) butNot: #( '1a' ).
	self assertInvalid: '\p{Lx}' at: 4.
	self assertInvalid: '\p{Cs}' at: 4
]

{ #category : 'tests' }
XSRegexTest >> testClassSubtraction [

	self assert: '[a-z-[aeiou]]+' matches: #( 'xyz' ) butNot: #( 'xaz' '-' ).
	self assert: '[a-z-[a-y-[b]]]+' matches: #( 'zb' ) butNot: #( 'a' 'y' )
]

{ #category : 'tests' }
XSRegexTest >> testClasses [

	self assert: '[abc-]' matches: #( 'a' '-' ) butNot: #( 'd' ).
	self assert: '[-abc]' matches: #( 'a' '-' ) butNot: #( 'd' ).
	self assert: '[^a-c]' matches: #( 'd' '^' ) butNot: #( 'b' ).
	self assert: '[a^]' matches: #( 'a' '^' ) butNot: #( 'b' ).
	self assert: '[\d\-x]+' matches: #( '1-x' ) butNot: #( 'd' ).
	self assertInvalid: '[+--]' at: 4
]

{ #category : 'tests' }
XSRegexTest >> testCounts [

	self assert: 'a{2,3}' matches: #( 'aa' 'aaa' ) butNot: #( 'a' 'aaaa' '' ).
	self assert: 'a{2}' matches: #( 'aa' ) butNot: #( 'a' 'aaa' ).
	self assert: 'a{2,}' matches: #( 'aa' 'aaaaaa' ) butNot: #( 'a' ).
	self assert: 'a{0,0}b' matches: #( 'b' ) butNot: #( 'ab' ).
	self assert: '(ab?){2,3}' matches: #( 'aa' 'abab' 'aba' 'aaab' ) butNot: #( 'a' 'ab' 'aaaa' ).
	self assert: '(a{2,3}){2}' matches: #( 'aaaa' 'aaaaa' 'aaaaaa' ) butNot: #( 'aaa' 'aaaaaaa' ).
	self assert: '(a{3}){0,2}' matches: #( '' 'aaa' 'aaaaaa' ) butNot: #( 'a' 'aaaa' ).
	self assert: '(a{2}){2,}' matches: #( 'aaaa' 'aaaaaa' ) butNot: #( 'aa' 'aaaaa' ).
	self assert: '(a?){3}' matches: #( '' 'a' 'aaa' ) butNot: #( 'aaaa' )
]

{ #category : 'tests' }
XSRegexTest >> testDot [

	self
		assert: '.'
		matches: {
				'a'.
				String tab }
		butNot: {
				''.
				String cr.
				String lf }
]

{ #category : 'tests' }
XSRegexTest >> testEscapes [

	self assert: '\\\|\.\?\*\+\(\)\{\}\-\[\]\^' matches: #( '\|.?*+(){}-[]^' ) butNot: #( '' ).
	self assert: '\n\r\t' matches: { (String lf , String cr , String tab) } butNot: #( 'nrt' ).
	self assert: '\s\S\d\D\w\W' matches: #( ' a1ab-' ) butNot: #( 'aa1ab-' )
]

{ #category : 'tests' }
XSRegexTest >> testInvalidPatterns [

	self assertInvalid: 'a**' at: 3.
	self assertInvalid: '*a' at: 1.
	self assertInvalid: '(a' at: 3.
	self assertInvalid: 'a)' at: 2.
	self assertInvalid: '[a' at: 3.
	self assertInvalid: '[]' at: 2.
	self assertInvalid: 'a{2,1}' at: 6.
	self assertInvalid: 'a{,1}' at: 3.
	self assertInvalid: '\q' at: 2.
	self assertInvalid: '[b-a]' at: 5.
	self assertInvalid: '[a-\d]' at: 6.
	self assertInvalid: '[a[b]]' at: 3.
	self assertInvalid: 'a\' at: 3
]

{ #category : 'tests' }
XSRegexTest >> testLargeCountStaysSmall [
	"The count is a number and not a million of terms, and the states are kept only up to a limit."

	| regex string |
	regex := XSRegex on: 'a{3,1000000}'.
	self deny: (regex matches: 'aa').
	string := String new: 20000 withAll: $a.
	self assert: (regex matches: string).
	self assert: regex stateCount <= regex stateLimit
]

{ #category : 'tests' }
XSRegexTest >> testManyAlternativesShareTheirStates [

	| regex |
	regex := XSRegex on: '(a|b|ab|ba)*c'.
	self assert: (regex matches: (String new: 1000 withAll: $a) , 'c').
	self assert: regex stateCount <= 5
]

{ #category : 'tests' }
XSRegexTest >> testNameCharacters [

	self assert: '\i\c*' matches: #( 'a:b-c.d1' '_x' ) butNot: #( '1a' '-a' 'a b' ).
	self assert: '[\i-[:]][\c-[:]]*' matches: #( 'ab' ) butNot: #( 'a:b' ':b' ).
	self assert: '\I\C' matches: #( '1 ' ) butNot: #( 'a ' '11' )
]

{ #category : 'tests - time' }
XSRegexTest >> testNestedCountsUseTheSpans [
	"The terms of one state are the pairs of counts that are open. There are too many of them here."

	| regex string time |
	regex := XSRegex on: '((a{10,99}b?){10,99}c?){10,99}'.
	string := String new: 1200 withAll: $a.
	time := [
		        self assert: (regex matches: string).
		        self deny: (regex matches: string , 'd') ] timeToRun.
	self assert: time < 30 seconds
]

{ #category : 'tests - time' }
XSRegexTest >> testNoPatternTakesExponentialTime [
	"Each of these patterns takes a time that doubles with every character in a program that tries one way after the other."

	| string |
	string := (String new: 2000 withAll: $a) , 'b'.
	#( '(a*)*' '(a|a)*' '(a|aa)+' '((a+)+)+' '(a*a*a*a*a*)*c' '(.*.*)*=' ) do: [ :pattern |
			| time |
			time := [ self deny: ((XSRegex on: pattern) matches: string) ] timeToRun.
			self assert: time < 2 seconds description: pattern ]
]

{ #category : 'tests' }
XSRegexTest >> testRandomPatternsMatchTheSameBothWays [
	"The automaton and the spans share only the parser. Compare them on random patterns."

	| random |
	random := Random seed: 2026.
	300 timesRepeat: [
			| pattern regex |
			pattern := self randomPatternOfDepth: 4 with: random.
			regex := XSRegex on: pattern.
			20 timesRepeat: [
					| string |
					string := String
						          new: (random nextInteger: 9) - 1
						          streamContents: [ :stream | (random nextInteger: 9) - 1 timesRepeat: [ stream nextPut: ('abc' atRandom: random) ] ].
					self
						assert: (regex matches: string) = ((XSRegexSpans on: string) matches: regex term)
						description: (String streamContents: [ :stream | stream << pattern << ' on ' << string ]) ] ]
]
