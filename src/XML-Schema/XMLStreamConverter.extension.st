Extension { #name : 'XMLStreamConverter' }

{ #category : '*XML-Schema' }
XMLStreamConverter >> nextCharacterFrom: aStream [
	"Answer the next character, also when it is U+FEFF, or nil at the end. See XSDecodingStream."

	^ self nextFromStream: aStream
]
