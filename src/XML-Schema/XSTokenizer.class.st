"
I am the tokenizer of XMLParser that also remembers where the current tag begins. The events of XMLParser do not tell the place.
"
Class {
	#name : 'XSTokenizer',
	#superclass : 'XMLWellFormedParserTokenizer',
	#instVars : [
		'tagLine',
		'tagColumn'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSTokenizer >> column [
	"The column where the reader is now."

	^ streamReader currentColumnNumber
]

{ #category : 'initialization' }
XSTokenizer >> initialize [

	super initialize.
	tagLine := 1.
	tagColumn := 1
]

{ #category : 'accessing' }
XSTokenizer >> line [
	"The line where the reader is now."

	^ streamReader currentLineNumber
]

{ #category : 'tokenizing' }
XSTokenizer >> nextTag [
	"The character < is read already, so the column of the reader, which counts from zero, is the place of it."

	tagLine := streamReader currentLineNumber.
	tagColumn := streamReader currentColumnNumber.
	^ super nextTag
]

{ #category : 'accessing' }
XSTokenizer >> tagColumn [

	^ tagColumn
]

{ #category : 'accessing' }
XSTokenizer >> tagLine [

	^ tagLine
]
