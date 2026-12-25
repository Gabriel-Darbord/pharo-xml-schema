Extension { #name : 'XMLUTFStreamConverter' }

{ #category : '*XML-Schema' }
XMLUTFStreamConverter >> nextCharacterFrom: aStream [

	^ (self nextCodePointFromStream: aStream) ifNotNil: [ :codePoint | codePoint asCharacter ]
]
