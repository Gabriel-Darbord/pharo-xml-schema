"
I am an element in the text of a document, known by its places: where its start tag starts and stops, where its end tag starts, and where it stops. An empty element has no end tag, and then endStart is after its stop.

XSDamage uses me to change a document without writing it anew.
"
Class {
	#name : 'XSTextElement',
	#superclass : 'Object',
	#instVars : [
		'text',
		'start',
		'tagStop',
		'endStart',
		'stop',
		'children'
	],
	#category : 'XML-Schema-Suite-Comparison',
	#package : 'XML-Schema-Suite',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
XSTextElement class >> in: aString from: aStart to: aStop [
	"The start tag goes from aStart to aStop."

	^ self new setText: aString start: aStart tagStop: aStop
]

{ #category : 'accessing' }
XSTextElement >> attributes [
	"Answer for each attribute an array: where it starts, where its name stops, where its value starts and where it stops, without the quotes. Declarations of namespaces do not count."

	| index result |
	result := OrderedCollection new.
	index := self nameStop + 1.
	[ index < tagStop ] whileTrue: [
			| nameStop first last |
			[ (text at: index) isSeparator ] whileTrue: [ index := index + 1 ].
			('/>' includes: (text at: index)) ifTrue: [ ^ result ].
			nameStop := (text indexOf: $= startingAt: index) - 1.
			first := nameStop + 2.
			[ (text at: first) isSeparator ] whileTrue: [ first := first + 1 ].
			last := text indexOf: (text at: first) startingAt: first + 1.
			((text copyFrom: index to: nameStop) beginsWith: 'xmlns') ifFalse: [
					result add: {
							index.
							nameStop.
							(first + 1).
							(last - 1) } ].
			index := last + 1 ].
	^ result
]

{ #category : 'accessing' }
XSTextElement >> children [

	^ children
]

{ #category : 'accessing' }
XSTextElement >> endStart [

	^ endStart
]

{ #category : 'accessing' }
XSTextElement >> endStart: aStart stop: aStop [

	endStart := aStart.
	stop := aStop
]

{ #category : 'testing' }
XSTextElement >> isEmptyTag [

	^ (text at: tagStop - 1) = $/
]

{ #category : 'accessing' }
XSTextElement >> name [

	^ text copyFrom: start + 1 to: self nameStop
]

{ #category : 'accessing' }
XSTextElement >> nameStop [
	"Where the name in my start tag stops."

	start + 1 to: tagStop do: [ :index |
			| character |
			character := text at: index.
			(character isSeparator or: [ '/>' includes: character ]) ifTrue: [ ^ index - 1 ] ].
	^ tagStop - 1
]

{ #category : 'printing' }
XSTextElement >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self name << ')'
]

{ #category : 'initialization' }
XSTextElement >> setText: aString start: aStart tagStop: aStop [

	text := aString.
	start := aStart.
	tagStop := aStop.
	stop := aStop.
	endStart := aStop + 1.
	children := OrderedCollection new
]

{ #category : 'accessing' }
XSTextElement >> source [

	^ text copyFrom: start to: stop
]

{ #category : 'accessing' }
XSTextElement >> start [

	^ start
]

{ #category : 'accessing' }
XSTextElement >> stop [

	^ stop
]

{ #category : 'accessing' }
XSTextElement >> tagStop [

	^ tagStop
]
