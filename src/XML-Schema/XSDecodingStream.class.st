"
I decode the bytes of a document for XMLParser, and keep every character.

The converters of XMLParser leave out U+FEFF wherever it stands. But only at the start of a document it is a mark that tells the encoding, and there the parser takes it away before it asks me for characters. Inside a text it is a character like any other one.
"
Class {
	#name : 'XSDecodingStream',
	#superclass : 'XMLDecodingReadStreamAdapter',
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSDecodingStream >> next [

	| character |
	peekChar ifNil: [ ^ streamConverter nextCharacterFrom: stream ].
	character := peekChar.
	prePeekStreamPosition := nil.
	peekChar := nil.
	^ character
]

{ #category : 'accessing' }
XSDecodingStream >> peek [

	^ peekChar ifNil: [
			  prePeekStreamPosition := stream position.
			  peekChar := streamConverter nextCharacterFrom: stream ]
]
