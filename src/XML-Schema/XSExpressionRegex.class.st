"
I am a pattern of the XPath function matches. Such a pattern is like one of XML Schema, but it can fit any part of a string, unless it begins with ^ or ends with $.

I do not support a ^ or a $ at another place, references to a group, groups that begin with (? and quantifiers that take as little as possible, such as a+?.

I know my pattern, so a call of matches can keep the last one of us in one variable, also when several processes use the call.

(XSExpressionRegex on: '^a|b$') matches: 'xb'
"
Class {
	#name : 'XSExpressionRegex',
	#superclass : 'Object',
	#instVars : [
		'regex',
		'pattern'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSExpressionRegex class >> on: aString [

	^ self new setPattern: aString
]

{ #category : 'private' }
XSExpressionRegex >> branchesOf: aString [

	| start result |
	start := 1.
	result := OrderedCollection new.
	self scan: aString do: [ :character :index :groups |
			(character = $| and: [ groups = 0 ]) ifTrue: [
					result add: (aString copyFrom: start to: index - 1).
					start := index + 1 ] ].
	result add: (aString allButFirst: start - 1).
	^ result
]

{ #category : 'private' }
XSExpressionRegex >> checkAnchorsIn: aString [

	self scan: aString do: [ :character :index :groups |
			| next |
			next := aString at: index + 1 ifAbsent: [ nil ].
			(character = $^ or: [ character = $$ ]) ifTrue: [ XSUnsupportedExpression signalFor: 'the sign ^ or $ inside of a pattern' ].
			(character = $( and: [ next = $? ]) ifTrue: [ XSUnsupportedExpression signalFor: 'a group with (? in a pattern' ].
			((#( $* $+ $? $} ) includes: character) and: [ next = $? ]) ifTrue: [
				XSUnsupportedExpression signalFor: 'a quantifier that takes as little as possible in a pattern' ] ]
]

{ #category : 'private' }
XSExpressionRegex >> endsWithAnchor: aString [

	^ aString isNotEmpty and: [ aString last = $$ and: [ (self escapesBefore: aString size in: aString) even ] ]
]

{ #category : 'private' }
XSExpressionRegex >> escapesBefore: anInteger in: aString [

	| index |
	index := anInteger - 1.
	[ index > 0 and: [ (aString at: index) = $\ ] ] whileTrue: [ index := index - 1 ].
	^ anInteger - 1 - index
]

{ #category : 'matching' }
XSExpressionRegex >> matches: aString [

	^ regex matches: aString
]

{ #category : 'accessing' }
XSExpressionRegex >> pattern [
	"The pattern as it was given."

	^ pattern
]

{ #category : 'private' }
XSExpressionRegex >> scan: aString do: aBlock [
	"Give each sign of the pattern with its index to aBlock, but not those after a backslash or in square brackets. The third argument counts the open round brackets."

	| index classes groups |
	index := 1.
	classes := groups := 0.
	[ index <= aString size ] whileTrue: [
			| character |
			character := aString at: index.
			character = $\
				ifTrue: [
						(aString at: index + 1 ifAbsent: [ $\ ]) isDigit ifTrue: [
							XSUnsupportedExpression signalFor: 'a reference to a group in a pattern' ].
						index := index + 1 ]
				ifFalse: [
						character = $[ ifTrue: [ classes := classes + 1 ].
						classes = 0 ifTrue: [
								character = $( ifTrue: [ groups := groups + 1 ].
								character = $) ifTrue: [ groups := groups - 1 ].
								aBlock value: character value: index value: groups ].
						character = $] ifTrue: [ classes := classes - 1 max: 0 ] ].
			index := index + 1 ]
]

{ #category : 'private' }
XSExpressionRegex >> setPattern: aString [
	"Every alternative at the top has its own begin and end."

	| anything whole |
	pattern := aString.
	anything := '[\s\S]*'.
	whole := '|' join: ((self branchesOf: aString) collect: [ :each |
				          | branch isOpen |
				          branch := each.
				          isOpen := branch isEmpty or: [ branch first ~= $^ ].
				          String streamContents: [ :stream |
						          isOpen
							          ifTrue: [ stream nextPutAll: anything ]
							          ifFalse: [ branch := branch allButFirst ].
						          isOpen := (self endsWithAnchor: branch) not.
						          isOpen ifFalse: [ branch := branch allButLast ].
						          self checkAnchorsIn: branch.
						          stream nextPutAll: branch.
						          isOpen ifTrue: [ stream nextPutAll: anything ] ] ]).
	regex := [ XSRegex11 on: whole ]
		         on: XSInvalidRegex
		         do: [ :error | XSExpressionError signal: 'FORX0002' because: ('The pattern {1} is wrong' format: { aString }) ]
]
