"
I read a pattern after appendix G of the second part of XML Schema 1.1. A hyphen can stand for itself everywhere in a class, unless it makes a range. A block that Unicode does not know is no error: it holds every character, as the standard advises.
	(XSRegexParser11 on: '[a-z-9]') parse
"
Class {
	#name : 'XSRegexParser11',
	#superclass : 'XSRegexParser',
	#category : 'XML-Schema-Regex',
	#package : 'XML-Schema',
	#tag : 'Regex'
}

{ #category : 'parsing - classes' }
XSRegexParser11 >> checkHyphenSince: anInteger [
	"In this version a hyphen can stand for itself everywhere."

	
]

{ #category : 'parsing - classes' }
XSRegexParser11 >> parseClassMemberSince: start [
	"Read a range, an escape or a single character. A hyphen after a character makes a range, unless the class ends or a subtraction follows. A hyphen that is not escaped cannot begin or end a range."

	| first last set isHyphen |
	isHyphen := self peek = $-.
	set := self parseClassCharacter.
	(self peek = $- and: [
		 self isAtSubtraction not and: [ self isBeforeSubtraction not and: [ (pattern at: position + 1 ifAbsent: [ nil ]) ~= $] ] ] ])
		ifFalse: [ ^ set ].
	self checkRangeEnd: set.
	position := position + 1.
	isHyphen | (self peek = $-) ifTrue: [ self fail: 'A hyphen cannot begin or end a range' ].
	last := self parseClassCharacter.
	self checkRangeEnd: last.
	first := set bounds first.
	last := last bounds first.
	first > last ifTrue: [ self fail: 'The range ends before it begins' ].
	^ XSCharacterSet from: first to: last
]

{ #category : 'accessing' }
XSRegexParser11 >> unicode [

	^ XSUnicode6
]

{ #category : 'parsing' }
XSRegexParser11 >> unknownPropertyFrom: anInteger [
	"The name of an unknown block is a warning only, and the escape then stands for every character. An unknown category stays an error."

	| name |
	name := pattern copyFrom: anInteger to: position - 2.
	^ ((name beginsWith: 'Is') and: [
		   name size > 2 and: [ name allSatisfy: [ :each | each asInteger < 128 and: [ each isAlphaNumeric or: [ each = $- ] ] ] ] ])
		  ifTrue: [ XSCharacterSet from: 0 to: 16r10FFFF ]
		  ifFalse: [ super unknownPropertyFrom: anInteger ]
]
