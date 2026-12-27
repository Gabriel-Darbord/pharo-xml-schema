"
I call a function of XPath, such as count(a). The functions are in XSFunctionLibrary.
"
Class {
	#name : 'XSFunctionCall',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'name',
		'selector',
		'arguments',
		'regex'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSFunctionCall class >> name: aString selector: aSelector arguments: aCollection [

	^ self new setName: aString selector: aSelector arguments: aCollection
]

{ #category : 'regular expressions' }
XSFunctionCall >> checkFlags: aString [
	"The function matches has four flags, and I support none of them."

	aString ifEmpty: [ ^ self ].
	(aString allSatisfy: [ :each | 'smix' includes: each ]) ifFalse: [
		XSExpressionError signal: 'FORX0001' because: ('The flags {1} are wrong' format: { aString printString }) ].
	XSUnsupportedExpression signalFor: 'the flags of the function matches'
]

{ #category : 'regular expressions' }
XSFunctionCall >> checkPattern [
	"Refuse flags or a pattern that this library does not support as soon as the schema is read. A wrong pattern makes the call fail when it is evaluated."

	| flags |
	name = 'matches' ifFalse: [ ^ self ].
	[
		flags := arguments size = 3
			         ifTrue: [
					         (arguments at: 3) isStringLiteral ifFalse: [ ^ self ].
					         (arguments at: 3) value value ]
			         ifFalse: [ '' ].
		self checkFlags: flags.
		(arguments at: 2) isStringLiteral ifTrue: [ self regexFor: (arguments at: 2) value value flags: flags ] ]
		on: XSExpressionError
		do: [ :error | "The call fails when it is evaluated." ]
]

{ #category : 'evaluating' }
XSFunctionCall >> evaluateIn: aFocus [

	^ (XSFunctionLibrary for: self in: aFocus) perform: selector
]

{ #category : 'testing' }
XSFunctionCall >> isInAlternativeProfile [

	^ name = 'not' and: [ arguments first isInAlternativeProfile ]
]

{ #category : 'testing' }
XSFunctionCall >> needsContent [
	"Some functions take the current item when they have no argument. The function root answers an element also for an attribute. Some only look at the name or the namespaces of an element, which is their last argument."

	(arguments isEmpty and: [ #( 'string' 'string-length' 'normalize-space' 'number' ) includes: name ]) ifTrue: [ ^ true ].
	name = 'root' ifTrue: [ ^ true ].
	(#( 'name' 'local-name' 'namespace-uri' 'node-name' 'in-scope-prefixes' 'resolve-QName' 'namespace-uri-for-prefix' ) includes:
		 name) ifFalse: [ ^ super needsContent ].
	arguments ifEmpty: [ ^ false ].
	^ arguments last needsContentToStart or: [ arguments allButLast anySatisfy: [ :each | each needsContent ] ]
]

{ #category : 'accessing' }
XSFunctionCall >> parts [

	^ arguments
]

{ #category : 'regular expressions' }
XSFunctionCall >> regexFor: aString flags: anotherString [
	"Answer the regular expression for the function matches. I keep the last one, because the pattern is nearly always the same. Several processes can use me at the same time, so I read and write it only once here."

	| known |
	self checkFlags: anotherString.
	known := regex.
	(known isNotNil and: [ known pattern = aString ]) ifTrue: [ ^ known ].
	known := XSExpressionRegex on: aString.
	regex := known.
	^ known
]

{ #category : 'private' }
XSFunctionCall >> setName: aString selector: aSelector arguments: aCollection [

	name := aString.
	selector := aSelector.
	arguments := aCollection
]
