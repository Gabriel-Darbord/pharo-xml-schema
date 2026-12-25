"
I am the driver of XMLParser with a tokenizer that knows the place of each tag, see XSTokenizer.

I also keep the value of the attribute xml:base as it is written. My superclass replaces it by the absolute address, so a validator would check another value than the document has.
"
Class {
	#name : 'XSParserDriver',
	#superclass : 'SAXParserDriver',
	#instVars : [
		'tokenizer'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'private' }
XSParserDriver >> handleReservedAttributes: aDictionary [

	| base |
	base := aDictionary removeKey: 'xml:base' ifAbsent: [ nil ].
	super handleReservedAttributes: aDictionary.
	base ifNotNil: [ aDictionary at: 'xml:base' put: base ]
]

{ #category : 'instance creation' }
XSParserDriver >> newTokenizerOn: aStringOrStream [

	^ tokenizer := super newTokenizerOn: aStringOrStream
]

{ #category : 'accessing' }
XSParserDriver >> tokenizer [

	^ tokenizer
]

{ #category : 'defaults' }
XSParserDriver >> tokenizerClass [

	^ XSTokenizer
]
