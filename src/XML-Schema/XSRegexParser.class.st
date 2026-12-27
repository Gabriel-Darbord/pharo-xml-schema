"
I read a pattern after the grammar of appendix F of the second part of the standard, and answer its term.

	(XSRegexParser on: '[a-z-[aeiou]]+') parse

A pattern outside the grammar signals XSInvalidRegex, with the position of the character that is wrong.
"
Class {
	#name : 'XSRegexParser',
	#superclass : 'Object',
	#instVars : [
		'pattern',
		'position'
	],
	#category : 'XML-Schema-Regex',
	#package : 'XML-Schema',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
XSRegexParser class >> on: aString [

	^ self new setPattern: aString
]

{ #category : 'scanning' }
XSRegexParser >> atEnd [

	^ position > pattern size
]

{ #category : 'parsing - classes' }
XSRegexParser >> checkHyphenSince: start [
	"A hyphen stands for itself only as the first or the last character of a class."

	(position = start or: [ (pattern at: position + 1 ifAbsent: [ nil ]) = $] ]) ifTrue: [ ^ self ].
	self isBeforeSubtraction ifTrue: [ ^ self ].
	self fail: 'A hyphen inside a character class needs a backslash'
]

{ #category : 'parsing - classes' }
XSRegexParser >> checkRangeEnd: aCharacterSet [

	(aCharacterSet bounds size = 2 and: [ aCharacterSet bounds first = aCharacterSet bounds second ]) ifFalse: [
		self fail: 'A range needs a single character at each end' ]
]

{ #category : 'scanning' }
XSRegexParser >> expect: aCharacter [

	(self skip: aCharacter) ifFalse: [
		self fail: (String streamContents: [ :stream | stream << 'The character ' << aCharacter asString << ' is missing' ]) ]
]

{ #category : 'scanning' }
XSRegexParser >> fail: aReason [

	^ XSInvalidRegex signalFor: pattern at: position because: aReason
]

{ #category : 'parsing - classes' }
XSRegexParser >> isAtSubtraction [

	^ self peek = $- and: [ (pattern at: position + 1 ifAbsent: [ nil ]) = $[ ]
]

{ #category : 'parsing - classes' }
XSRegexParser >> isBeforeSubtraction [

	^ (pattern at: position + 1 ifAbsent: [ nil ]) = $- and: [ (pattern at: position + 2 ifAbsent: [ nil ]) = $[ ]
]

{ #category : 'parsing' }
XSRegexParser >> parse [
	"Answer the term for the whole pattern."

	| term |
	term := self parseChoice.
	self atEnd ifFalse: [ self fail: 'There is no parenthesis to close' ].
	^ term
]

{ #category : 'parsing' }
XSRegexParser >> parseAtom [

	| character term |
	(self skip: $() ifTrue: [
			term := self parseChoice.
			self expect: $).
			^ term ].
	(self skip: $[) ifTrue: [ ^ XSLeafTerm on: self parseClassExpression ].
	character := self peek.
	('?*+{}]' includes: character) ifTrue: [ self fail: 'This character has a special meaning and needs a backslash' ].
	position := position + 1.
	character = $\ ifTrue: [ ^ XSLeafTerm on: self parseEscape ].
	character = $. ifTrue: [ ^ XSLeafTerm on: (XSCharacterSet withAll: String crlf) complement ].
	^ XSLeafTerm on: (XSCharacterSet with: character)
]

{ #category : 'parsing' }
XSRegexParser >> parseBranch [
	"The sequence is nested to the right, so that what follows a character is a part of the term and not a copy."

	| pieces |
	pieces := OrderedCollection new.
	[ self atEnd or: [ self peek = $| or: [ self peek = $) ] ] ] whileFalse: [ pieces add: self parsePiece ].
	^ pieces reversed inject: XSEmptyTerm instance into: [ :rest :piece | piece then: rest ]
]

{ #category : 'parsing' }
XSRegexParser >> parseChoice [

	| branches |
	branches := OrderedCollection with: self parseBranch.
	[ self skip: $| ] whileTrue: [ branches add: self parseBranch ].
	^ XSChoiceTerm of: branches
]

{ #category : 'parsing - classes' }
XSRegexParser >> parseClassCharacter [

	| character |
	character := self peek.
	character = $[ ifTrue: [ self fail: 'An opening bracket inside a character class needs a backslash' ].
	position := position + 1.
	^ character = $\
		  ifTrue: [ self parseEscape ]
		  ifFalse: [ XSCharacterSet with: character ]
]

{ #category : 'parsing - classes' }
XSRegexParser >> parseClassExpression [
	"Read a class after its opening bracket. A hyphen before an opening bracket subtracts the class that follows, and nothing can follow that one."

	| negative sets result start |
	negative := self skip: $^.
	start := position.
	sets := OrderedCollection new.
	[ self peek = $] or: [ position > start and: [ self isAtSubtraction ] ] ] whileFalse: [
		sets add: (self parseClassMemberSince: start) ].
	sets ifEmpty: [ self fail: 'A character class needs at least one character' ].
	result := XSCharacterSet unionAll: sets.
	negative ifTrue: [ result := result complement ].
	self isAtSubtraction ifTrue: [
			position := position + 2.
			result := result difference: self parseClassExpression ].
	self expect: $].
	^ result
]

{ #category : 'parsing - classes' }
XSRegexParser >> parseClassMemberSince: start [
	"Read a range, an escape or a single character. The class began at start."

	| first last set |
	self peek = $- ifTrue: [
			self checkHyphenSince: start.
			position := position + 1.
			^ XSCharacterSet with: $- ].
	set := self parseClassCharacter.
	(self peek = $- and: [ self isAtSubtraction not and: [ (pattern at: position + 1 ifAbsent: [ nil ]) ~= $] ] ]) ifFalse: [ ^ set ].
	self checkRangeEnd: set.
	position := position + 1.
	self peek = $- ifTrue: [ self fail: 'A range cannot end with a hyphen that has no backslash' ].
	last := self parseClassCharacter.
	self checkRangeEnd: last.
	first := set bounds first.
	last := last bounds first.
	first > last ifTrue: [ self fail: 'The range ends before it begins' ].
	^ XSCharacterSet from: first to: last
]

{ #category : 'parsing - escapes' }
XSRegexParser >> parseEscape [
	"Read an escape after its backslash."

	| character |
	character := self peek.
	position := position + 1.
	('\|.?*+(){}-[]^' includes: character) ifTrue: [ ^ XSCharacterSet with: character ].
	character = $n ifTrue: [ ^ XSCharacterSet with: Character lf ].
	character = $r ifTrue: [ ^ XSCharacterSet with: Character cr ].
	character = $t ifTrue: [ ^ XSCharacterSet with: Character tab ].
	character = $p ifTrue: [ ^ self parseProperty ].
	character = $P ifTrue: [ ^ self parseProperty complement ].
	^ (self setForEscape: character asLowercase)
		  ifNil: [
				  position := position - 1.
				  self fail: 'There is no such escape' ]
		  ifNotNil: [ :set |
				  character isUppercase
					  ifTrue: [ set complement ]
					  ifFalse: [ set ] ]
]

{ #category : 'parsing' }
XSRegexParser >> parseNumber [

	| start |
	start := position.
	[ self atEnd not and: [ self peek between: $0 and: $9 ] ] whileTrue: [ position := position + 1 ].
	start = position ifTrue: [ self fail: 'A count is missing' ].
	^ (pattern copyFrom: start to: position - 1) asInteger
]

{ #category : 'parsing' }
XSRegexParser >> parsePiece [

	| atom |
	atom := self parseAtom.
	self atEnd ifTrue: [ ^ atom ].
	(self skip: $?) ifTrue: [ ^ atom from: 0 to: 1 ].
	(self skip: $*) ifTrue: [ ^ atom from: 0 to: nil ].
	(self skip: $+) ifTrue: [ ^ atom from: 1 to: nil ].
	(self skip: ${) ifTrue: [ ^ self parseQuantityOf: atom ].
	^ atom
]

{ #category : 'parsing - escapes' }
XSRegexParser >> parseProperty [

	| start name |
	self expect: ${.
	start := position.
	[ self peek = $} ] whileFalse: [ position := position + 1 ].
	name := pattern copyFrom: start to: position - 1.
	position := position + 1.
	^ ((name beginsWith: 'Is')
		   ifTrue: [ self unicode blockNamed: (name allButFirst: 2) ]
		   ifFalse: [ self unicode categoryNamed: name ]) ifNil: [ self unknownPropertyFrom: start ]
]

{ #category : 'parsing' }
XSRegexParser >> parseQuantityOf: aTerm [

	| min max |
	min := max := self parseNumber.
	(self skip: $,) ifTrue: [
			max := self peek = $}
				       ifTrue: [ nil ]
				       ifFalse: [ self parseNumber ] ].
	(max isNotNil and: [ max < min ]) ifTrue: [ self fail: 'The first count is greater than the second' ].
	self expect: $}.
	^ aTerm from: min to: max
]

{ #category : 'scanning' }
XSRegexParser >> peek [

	^ pattern at: position ifAbsent: [ self fail: 'The pattern ends too early' ]
]

{ #category : 'parsing - escapes' }
XSRegexParser >> setForEscape: aCharacter [

	aCharacter = $s ifTrue: [ ^ XSCharacterSet withAll: String space , String tab , String crlf ].
	aCharacter = $d ifTrue: [ ^ self unicode categoryNamed: 'Nd' ].
	aCharacter = $i ifTrue: [ ^ self unicode initialNameCharacters ].
	aCharacter = $c ifTrue: [ ^ self unicode nameCharacters ].
	aCharacter = $w ifTrue: [
		^ (XSCharacterSet unionAll: (#( 'P' 'Z' 'C' ) collect: [ :each | self unicode categoryNamed: each ])) complement ].
	^ nil
]

{ #category : 'initialization' }
XSRegexParser >> setPattern: aString [

	pattern := aString.
	position := 1
]

{ #category : 'scanning' }
XSRegexParser >> skip: aCharacter [
	"Step over aCharacter and answer true when it comes next."

	(self atEnd not and: [ (pattern at: position) = aCharacter ]) ifFalse: [ ^ false ].
	position := position + 1.
	^ true
]

{ #category : 'accessing' }
XSRegexParser >> unicode [
	"The class with the tables of Unicode that my version of the standard names."

	^ XSUnicode
]

{ #category : 'parsing' }
XSRegexParser >> unknownPropertyFrom: anInteger [
	"Unicode has no category or block of the name that begins at anInteger."

	position := anInteger.
	^ self fail: 'Unicode has no category or block of this name'
]
