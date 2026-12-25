"
I change one thing in a document, by chance: I remove, repeat, move or rename an element or an attribute, or I give it another value. The same seed always makes the same change, on every version of Pharo.

	(XSDamage of: '<a><b/><c/></a>' seed: 7) damagedText

Most of my changes leave the document well-formed, so that the schema has to find the error. Some of them change nothing that a schema forbids.
"
Class {
	#name : 'XSDamage',
	#superclass : 'Object',
	#instVars : [
		'text',
		'elements',
		'state',
		'description'
	],
	#category : 'XML-Schema-Suite-Comparison',
	#package : 'XML-Schema-Suite',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
XSDamage class >> of: aString seed: anInteger [

	^ self new setText: aString seed: anInteger
]

{ #category : 'changes' }
XSDamage >> addAttribute [
	"Give an attribute of one element to another one."

	| attribute element |
	attribute := self attribute ifNil: [ ^ nil ].
	element := self oneOf: elements.
	^ self put: ' ' , (text copyFrom: attribute first to: attribute last + 1) at: element nameStop + 1
]

{ #category : 'changes' }
XSDamage >> addElement [
	"Put an empty element with a name of the document at the end of an element."

	| element |
	element := self oneOf: elements.
	element isEmptyTag ifTrue: [ ^ nil ].
	^ self put: ('<{1}/>' format: { (self oneOf: elements) name }) at: element endStart
]

{ #category : 'changes' }
XSDamage >> addNil [

	| element |
	element := self oneOf: elements.
	^ self
		  put:
		  (' xmlns:xsj="http://www.w3.org/2001/XMLSchema-instance" xsj:nil="{1}"' format: { (self oneOf: #( 'true' 'false' 'x' )) })
		  at: element nameStop + 1
]

{ #category : 'changes' }
XSDamage >> addText [

	| element |
	element := self oneOf: elements.
	element isEmptyTag ifTrue: [ ^ nil ].
	^ self put: 'text' at: element endStart
]

{ #category : 'changes' }
XSDamage >> addType [

	| element type |
	element := self oneOf: elements.
	type := self oneOf: #( 'xs:string' 'xs:int' 'xs:anyType' 'xs:nothing' 'nothing' ).
	^ self
		  put:
			  (' xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:xsj="http://www.w3.org/2001/XMLSchema-instance" xsj:type="{1}"' format:
				   { type })
		  at: element nameStop + 1
]

{ #category : 'private' }
XSDamage >> attribute [
	"Answer an attribute of any element, or nil when that one has none."

	| attributes |
	attributes := (self oneOf: elements) attributes.
	^ attributes ifNotEmpty: [ self oneOf: attributes ] ifEmpty: [ nil ]
]

{ #category : 'changes' }
XSDamage >> changeNamespace [

	| element |
	element := self innerElement ifNil: [ ^ nil ].
	(element source includesSubstring: 'xmlns=') ifTrue: [ ^ nil ].
	^ self put: ' xmlns="urn:other"' at: element nameStop + 1
]

{ #category : 'changes' }
XSDamage >> changeText [

	| element |
	element := self oneOf: elements.
	(element isEmptyTag or: [ element children isNotEmpty ]) ifTrue: [ ^ nil ].
	^ self replaceFrom: element tagStop + 1 to: element endStart - 1 with: self someText
]

{ #category : 'changes' }
XSDamage >> changeValue [

	^ self attribute ifNotNil: [ :attribute | self replaceFrom: attribute third to: attribute last with: self someText ]
]

{ #category : 'damaging' }
XSDamage >> changes [
	"The more often a change stands here, the more often I make it."

	^ #( removeElement removeElement repeatElement swapElements moveElement renameElement removeAttribute removeAttribute
	     renameAttribute addAttribute changeValue changeValue changeValue copyValue changeText changeText changeText addText addElement
	     addType addNil changeNamespace removeCharacter )
]

{ #category : 'changes' }
XSDamage >> copyValue [
	"Take the value of another attribute, so that an ID can stand twice."

	| attribute other |
	attribute := self attribute ifNil: [ ^ nil ].
	other := self attribute ifNil: [ ^ nil ].
	^ self replaceFrom: attribute third to: attribute last with: ((text copyFrom: other third to: other last) copyWithoutAll: '"''')
]

{ #category : 'damaging' }
XSDamage >> damagedText [
	"Answer the document with one change. A change that this document has no place for gives way to another one."

	| result |
	[ result isNil ] whileTrue: [
			description := self oneOf: self changes.
			result := self perform: description asSymbol ].
	^ result
]

{ #category : 'accessing' }
XSDamage >> description [
	"What I changed, for people."

	^ description
]

{ #category : 'accessing' }
XSDamage >> elements [

	^ elements
]

{ #category : 'reading' }
XSDamage >> findElements [
	"Go from one < to the next one. The document is well-formed."

	| index open |
	open := OrderedCollection new.
	index := 1.
	[ (index := text indexOf: $< startingAt: index) > 0 ] whileTrue: [
		index := (self stopOfMarkupAt: index) ifNil: [ self readTagAt: index open: open ] ifNotNil: [ :stop | stop + 1 ] ]
]

{ #category : 'private' }
XSDamage >> innerElement [
	"Answer any element but the root, or nil."

	elements size < 2 ifTrue: [ ^ nil ].
	^ elements at: 1 + (self next: elements size - 1)
]

{ #category : 'changes' }
XSDamage >> moveElement [
	"Put an element before another one that comes later in the document."

	| element target |
	element := self innerElement ifNil: [ ^ nil ].
	target := self innerElement.
	target start > element stop ifFalse: [ ^ nil ].
	^ self
		  replaceFrom: element start
		  to: target start - 1
		  with:
		  (String streamContents: [ :stream | stream << (text copyFrom: element stop + 1 to: target start - 1) << element source ])
]

{ #category : 'chance' }
XSDamage >> next: anInteger [
	"Answer a number from 1 to anInteger. This is the generator of Park and Miller, so that each version of Pharo makes the same documents."

	state := state * 48271 \\ 2147483647.
	^ state // 7 \\ anInteger + 1
]

{ #category : 'chance' }
XSDamage >> oneOf: aCollection [

	^ aCollection at: (self next: aCollection size)
]

{ #category : 'private' }
XSDamage >> put: aString at: anInteger [
	"Put aString before the character at anInteger."

	^ self replaceFrom: anInteger to: anInteger - 1 with: aString
]

{ #category : 'reading' }
XSDamage >> readTagAt: anInteger open: aCollection [
	"Answer the index after the tag."

	| stop element |
	stop := self stopOfTagAt: anInteger.
	(text at: anInteger + 1) = $/ ifTrue: [
			aCollection removeLast endStart: anInteger stop: stop.
			^ stop + 1 ].
	element := XSTextElement in: text from: anInteger to: stop.
	aCollection ifNotEmpty: [ aCollection last children add: element ].
	elements add: element.
	element isEmptyTag ifFalse: [ aCollection add: element ].
	^ stop + 1
]

{ #category : 'changes' }
XSDamage >> removeAttribute [

	^ self attribute ifNotNil: [ :attribute | self replaceFrom: attribute first to: attribute last + 1 with: '' ]
]

{ #category : 'changes' }
XSDamage >> removeCharacter [
	"Often the document is no XML any more."

	| index |
	index := self next: text size.
	^ self replaceFrom: index to: index with: ''
]

{ #category : 'changes' }
XSDamage >> removeElement [

	^ self innerElement ifNotNil: [ :element | self replaceFrom: element start to: element stop with: '' ]
]

{ #category : 'changes' }
XSDamage >> renameAttribute [

	| attribute other |
	attribute := self attribute ifNil: [ ^ nil ].
	other := self attribute ifNil: [ ^ nil ].
	^ self replaceFrom: attribute first to: attribute second with: (text copyFrom: other first to: other second)
]

{ #category : 'changes' }
XSDamage >> renameElement [

	| element name |
	element := self oneOf: elements.
	name := (self oneOf: elements) name.
	(name = element name or: [ element isEmptyTag ]) ifTrue: [ ^ nil ].
	^ self replaceFrom: element start to: element stop with: (String streamContents: [ :stream |
			   stream << '<' << name << (text copyFrom: element nameStop + 1 to: element endStart - 1) << '</' << name << '>' ])
]

{ #category : 'changes' }
XSDamage >> repeatElement [

	^ self innerElement ifNotNil: [ :element | self put: element source at: element stop + 1 ]
]

{ #category : 'private' }
XSDamage >> replaceFrom: aStart to: aStop with: aString [

	^ text copyReplaceFrom: aStart to: aStop with: aString
]

{ #category : 'initialization' }
XSDamage >> setText: aString seed: anInteger [

	text := aString.
	state := anInteger \\ 2147483646 + 1.
	elements := OrderedCollection new.
	self findElements
]

{ #category : 'private' }
XSDamage >> someText [

	^ self oneOf:
		  #( '' ' ' '0' '1' '-1' '01' '1.5' '1e3' '99999999999999999999' 'true' 'TRUE' 'x' 'a b' ' x ' '2026-02-30' '2026-12-25'
		     '2026-12-25T10:00:00Z' '24:00:00' 'http://e.org/a b' '%zz' ':' 'p:x' 'FF00' '-INF' 'P1Y' 'en-US' '1.0.0' )
]

{ #category : 'reading' }
XSDamage >> stopOfMarkupAt: anInteger [
	"Answer where a comment, a CDATA section, an instruction or a document type stops, or nil for a tag."

	#( '<!--' '-->' '<![CDATA[' ']]>' '<?' '?>' '<!DOCTYPE' '>' ) pairsDo: [ :start :stop |
		(text includesSubstring: start at: anInteger) ifTrue: [ ^ (text findString: stop startingAt: anInteger) + stop size - 1 ] ].
	^ nil
]

{ #category : 'reading' }
XSDamage >> stopOfTagAt: anInteger [
	"The character > can be a part of an attribute value."

	| quote |
	anInteger to: text size do: [ :index |
			| character |
			character := text at: index.
			quote
				ifNil: [
						character = $> ifTrue: [ ^ index ].
						('"''' includes: character) ifTrue: [ quote := character ] ]
				ifNotNil: [ character = quote ifTrue: [ quote := nil ] ] ].
	^ text size
]

{ #category : 'changes' }
XSDamage >> swapElements [

	| parent index first second |
	parent := self oneOf: elements.
	parent children size < 2 ifTrue: [ ^ nil ].
	index := self next: parent children size - 1.
	first := parent children at: index.
	second := parent children at: index + 1.
	^ self replaceFrom: first start to: second stop with: (String streamContents: [ :stream |
			   stream << second source << (text copyFrom: first stop + 1 to: second start - 1) << first source ])
]
