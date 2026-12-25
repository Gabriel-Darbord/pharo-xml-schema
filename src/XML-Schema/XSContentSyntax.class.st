"
I read a content model from a short notation, close to that of a DTD, into an XSTerm. The leaves hold associations from the name of an element to the name of its definition.

	(XSContentSyntax read: 'annotation?, (restriction:simpleRestriction | list | union)') isNullable. ""false""

A name without a colon stands for itself on both sides.
"
Class {
	#name : 'XSContentSyntax',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'position'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'reading' }
XSContentSyntax class >> read: aString [

	^ self new read: aString
]

{ #category : 'reading' }
XSContentSyntax >> next [

	| token |
	token := self peek.
	position := position + 1.
	^ token
]

{ #category : 'reading' }
XSContentSyntax >> peek [

	^ tokens at: position ifAbsent: [ '' ]
]

{ #category : 'reading' }
XSContentSyntax >> read: aString [

	tokens := self tokensOf: aString.
	position := 1.
	^ tokens ifEmpty: [ XSEmptyTerm instance ] ifNotEmpty: [ self readChoice ]
]

{ #category : 'reading' }
XSContentSyntax >> readAtom [

	| token parts term |
	token := self next.
	token = '(' ifTrue: [
			term := self readChoice.
			self next.
			^ term ].
	parts := token splitOn: $:.
	^ XSLeafTerm on: parts first -> parts last
]

{ #category : 'reading' }
XSContentSyntax >> readChoice [

	| term |
	term := self readSequence.
	[ self peek = '|' ] whileTrue: [
			self next.
			term := term or: self readSequence ].
	^ term
]

{ #category : 'reading' }
XSContentSyntax >> readCounted [

	| term |
	term := self readAtom.
	self peek = '?' ifTrue: [
			self next.
			^ term from: 0 to: 1 ].
	self peek = '*' ifTrue: [
			self next.
			^ term from: 0 to: nil ].
	self peek = '+' ifTrue: [
			self next.
			^ term from: 1 to: nil ].
	^ term
]

{ #category : 'reading' }
XSContentSyntax >> readSequence [

	| terms |
	terms := OrderedCollection with: self readCounted.
	[ self peek = ',' ] whileTrue: [
			self next.
			terms addFirst: self readCounted ].
	^ terms inject: XSEmptyTerm instance into: [ :rest :each | each then: rest ]
]

{ #category : 'reading' }
XSContentSyntax >> tokensOf: aString [

	^ aString allRegexMatches: '[(),|*+?]|[^(),|*+? ]+'
]
