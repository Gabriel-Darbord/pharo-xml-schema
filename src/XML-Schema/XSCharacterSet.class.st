"
I am an immutable set of characters, given by their code points.

I hold sorted ranges that neither overlap nor touch, as one flat array: first code, last code, first code, and so on. The size of a set thus depends on its ranges, never on its characters, and every operation is linear in the ranges.

	vowels := XSCharacterSet withAll: 'aeiou'.
	consonants := (XSCharacterSet from: $a asInteger to: $z asInteger) difference: vowels.
	consonants includesCode: $b asInteger. ""true""
"
Class {
	#name : 'XSCharacterSet',
	#superclass : 'Object',
	#instVars : [
		'bounds'
	],
	#category : 'XML-Schema-Regex',
	#package : 'XML-Schema',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
XSCharacterSet class >> all [
	"All code points of Unicode."

	^ self from: 0 to: 16r10FFFF
]

{ #category : 'instance creation' }
XSCharacterSet class >> empty [

	^ self new setBounds: #(  )
]

{ #category : 'instance creation' }
XSCharacterSet class >> from: first to: last [

	^ self new setBounds: {
			  first.
			  last }
]

{ #category : 'instance creation' }
XSCharacterSet class >> ranges: aCollection [
	"Answer the set of the characters in the ranges of aCollection, given as associations from the first to the last code. They can overlap and come in any order."

	| bounds |
	bounds := OrderedCollection new.
	(aCollection sorted: [ :a :b | a key <= b key ]) do: [ :range |
			(bounds isNotEmpty and: [ range key <= (bounds last + 1) ])
				ifTrue: [ bounds at: bounds size put: (bounds last max: range value) ]
				ifFalse: [
						bounds
							add: range key;
							add: range value ] ].
	^ self new setBounds: bounds asArray
]

{ #category : 'instance creation' }
XSCharacterSet class >> unionAll: aCollection [
	"Answer the union of the sets of aCollection."

	aCollection size = 1 ifTrue: [ ^ aCollection anyOne ].
	^ self ranges: (aCollection flatCollect: [ :each | each ranges ])
]

{ #category : 'instance creation' }
XSCharacterSet class >> with: aCharacter [

	^ self from: aCharacter asInteger to: aCharacter asInteger
]

{ #category : 'instance creation' }
XSCharacterSet class >> withAll: aString [

	^ self ranges: (aString asArray collect: [ :each | each asInteger -> each asInteger ])
]

{ #category : 'comparing' }
XSCharacterSet >> = anObject [

	^ self class = anObject class and: [ bounds = anObject bounds ]
]

{ #category : 'accessing' }
XSCharacterSet >> bounds [

	^ bounds
]

{ #category : 'operations' }
XSCharacterSet >> complement [
	"Answer all the characters that I leave out."

	| next ranges |
	next := 0.
	ranges := OrderedCollection new.
	self ranges do: [ :range |
			next < range key ifTrue: [ ranges add: next -> (range key - 1) ].
			next := range value + 1 ].
	next <= 16r10FFFF ifTrue: [ ranges add: next -> 16r10FFFF ].
	^ self class ranges: ranges
]

{ #category : 'operations' }
XSCharacterSet >> difference: aCharacterSet [

	^ (self complement union: aCharacterSet) complement
]

{ #category : 'comparing' }
XSCharacterSet >> hash [

	^ bounds hash
]

{ #category : 'testing' }
XSCharacterSet >> includesCode: anInteger [
	"Search the last bound that is not greater than anInteger. An odd index is the start of a range; an even one is its end, which is part of the range."

	| low high middle |
	low := 0.
	high := bounds size.
	[ low < high ] whileTrue: [
			middle := low + high + 1 // 2.
			(bounds at: middle) <= anInteger
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle - 1 ] ].
	^ low odd or: [ low > 0 and: [ (bounds at: low) = anInteger ] ]
]

{ #category : 'testing' }
XSCharacterSet >> isEmpty [

	^ bounds isEmpty
]

{ #category : 'printing' }
XSCharacterSet >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	self ranges
		do: [ :range |
				aStream nextPutAll: (range key printStringBase: 16).
				range key = range value ifFalse: [
						aStream
							nextPut: $-;
							nextPutAll: (range value printStringBase: 16) ] ]
		separatedBy: [ aStream space ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
XSCharacterSet >> ranges [
	"Answer my ranges in order, as associations from the first to the last code."

	^ (1 to: bounds size by: 2) collect: [ :index | (bounds at: index) -> (bounds at: index + 1) ]
]

{ #category : 'initialization' }
XSCharacterSet >> setBounds: anArray [

	bounds := anArray
]

{ #category : 'operations' }
XSCharacterSet >> union: aCharacterSet [

	^ self class unionAll: {
			  self.
			  aCharacterSet }
]
