Extension { #name : 'XMLUTF8StreamConverter' }

{ #category : '*XML-Schema' }
XMLUTF8StreamConverter >> nextCharacterFrom: aStream [

	| byte |
	aStream atEnd ifTrue: [ ^ nil ].
	byte := aStream next asInteger.
	byte < 128 ifTrue: [ ^ byte asCharacter ].
	^ (self nextMultiByteCodePointStartingWith: byte fromStream: aStream) asCharacter
]
