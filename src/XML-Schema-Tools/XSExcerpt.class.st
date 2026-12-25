"
I am some lines of a document around an error, so that also the errors of a large file can be shown in the text.

	report := schema validate: '<total>x</total>'.
	excerpt := XSExcerpt of: report source around: report problems first line.
	excerpt text.
	excerpt intervalOf: report problems first

The source is a string, bytes or a file. Bytes are decoded as the document declares. A report of a stream or of a tree has no source, and then I am empty.
"
Class {
	#name : 'XSExcerpt',
	#superclass : 'Object',
	#instVars : [
		'lines',
		'firstLine'
	],
	#category : 'XML-Schema-Tools',
	#package : 'XML-Schema-Tools'
}

{ #category : 'private' }
XSExcerpt class >> charactersOf: aSource do: aBlock [
	"Call aBlock with a stream of the characters of a string, of bytes or of a file."

	aSource isString ifTrue: [ ^ aBlock value: aSource readStream ].
	aSource isCollection ifTrue: [ ^ aBlock value: (self decoded: aSource readStream) ].
	aSource binaryReadStreamDo: [ :stream | aBlock value: (self decoded: stream) ]
]

{ #category : 'private' }
XSExcerpt class >> decoded: aStream [
	"Answer the characters of the bytes in aStream. The first bytes tell the encoding, or else the XML declaration names it. Without both it is UTF-8."

	| start encoding decoding |
	start := (aStream next: 200) asByteArray asString.
	decoding := XSDecodingStream nonDecodingOn: aStream.
	decoding detectEncoding.
	(decoding hasNullStreamConverter or: [ decoding hasImplicitStreamConverter ]) ifFalse: [ ^ decoding ].
	encoding := 'encoding *= *[^A-Za-z]([A-Za-z0-9._-]+)' asRegex.
	(encoding search: start) ifTrue: [ decoding streamConverter: (encoding subexpression: 2) asXMLStreamConverter ].
	^ decoding
]

{ #category : 'instance creation' }
XSExcerpt class >> of: aSource around: aProblem [
	"Answer the lines of aSource around aProblem."

	^ self of: aSource around: aProblem lines: 25
]

{ #category : 'instance creation' }
XSExcerpt class >> of: aSource around: aProblem lines: aCount [
	"Answer the line of aProblem, with aCount lines before it and as many after it."

	| excerpt |
	excerpt := self new.
	(aSource isNil or: [ aProblem line isNil ]) ifTrue: [ ^ excerpt ].
	self charactersOf: aSource do: [ :stream |
			excerpt
				read: stream
				from: (aProblem line - aCount max: 1)
				to: aProblem line + aCount ].
	^ excerpt
]

{ #category : 'accessing' }
XSExcerpt >> firstLine [
	"The number of my first line in the document."

	^ firstLine
]

{ #category : 'testing' }
XSExcerpt >> includes: aProblem [

	^ aProblem line isNotNil and: [ aProblem line between: firstLine and: self lastLine ]
]

{ #category : 'initialization' }
XSExcerpt >> initialize [

	super initialize.
	lines := OrderedCollection new.
	firstLine := 1
]

{ #category : 'accessing' }
XSExcerpt >> intervalOf: aProblem [
	"Answer where aProblem is in my text: the whole tag when it starts there, or else one character."

	| line column start |
	line := lines at: aProblem line - firstLine + 1.
	column := aProblem column max: 1.
	start := column.
	1 to: aProblem line - firstLine do: [ :each | start := start + (lines at: each) size + 1 ].
	^ (line at: column ifAbsent: [ nil ]) = $<
		  ifTrue: [ start to: start - column + (line indexOf: $> startingAt: column ifAbsent: [ line size ]) ]
		  ifFalse: [ start to: start ]
]

{ #category : 'testing' }
XSExcerpt >> isEmpty [

	^ lines isEmpty
]

{ #category : 'accessing' }
XSExcerpt >> lastLine [

	^ firstLine + lines size - 1
]

{ #category : 'private' }
XSExcerpt >> nextLineOf: aStream [
	"A line ends as XML says: with a line feed, a carriage return, or both."

	^ String streamContents: [ :line |
			  | character |
			  [ (character := aStream next) isNil or: [ character = Character lf or: [ character = Character cr ] ] ] whileFalse: [
				  line nextPut: character ].
			  (character = Character cr and: [ aStream peek = Character lf ]) ifTrue: [ aStream next ] ]
]

{ #category : 'reading' }
XSExcerpt >> read: aStream from: aFirst to: aLast [
	"Keep these lines of a stream of characters. Bytes that mean no character end the excerpt."

	firstLine := aFirst.
	[
		1 to: aLast do: [ :each |
				| line |
				aStream atEnd ifTrue: [ ^ self ].
				line := self nextLineOf: aStream.
				each >= aFirst ifTrue: [ lines add: line ] ] ]
		on: XMLEncodingException
		do: [ ^ self ]
]

{ #category : 'accessing' }
XSExcerpt >> text [

	^ String cr join: lines
]
