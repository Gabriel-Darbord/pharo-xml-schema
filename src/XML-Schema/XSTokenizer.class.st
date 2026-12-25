"
I am the tokenizer of XMLParser that also remembers where the current tag begins. The events of XMLParser do not tell the place.
"
Class {
	#name : 'XSTokenizer',
	#superclass : 'XMLWellFormedParserTokenizer',
	#instVars : [
		'tagLine',
		'tagColumn',
		'replaced'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'entity replacing' }
XSTokenizer >> addPushedBackEntity: aPushedBackEntity [
	"A few entities that name each other several times can stand for a huge text. So I count what I put in place of all of them."

	replaced := replaced + aPushedBackEntity replacement size.
	replaced > self entityLimit ifTrue: [ XMLLimitException signal: 'The entities stand for too much text' ].
	^ super addPushedBackEntity: aPushedBackEntity
]

{ #category : 'accessing' }
XSTokenizer >> column [
	"The column where the reader is now."

	^ streamReader currentColumnNumber
]

{ #category : 'defaults' }
XSTokenizer >> entityLimit [
	"The number of characters that all entities of a document together can stand for."

	^ 10000000
]

{ #category : 'initialization' }
XSTokenizer >> initialize [

	super initialize.
	tagLine := 1.
	tagColumn := 1.
	replaced := 0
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
