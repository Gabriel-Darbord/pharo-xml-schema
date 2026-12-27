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
		'regex',
		'regexSource'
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
XSFunctionCall >> checkPattern [
	"Refuse a pattern that this library does not support as soon as the schema is read."

	(name = 'matches' and: [ (arguments at: 2) isStringLiteral ]) ifFalse: [ ^ self ].
	(arguments size = 3 and: [ (arguments at: 3) isStringLiteral not ]) ifTrue: [ ^ self ].
	[
		self regexFor: (arguments at: 2) value value flags: (arguments size = 3
				 ifTrue: [ (arguments at: 3) value value ]
				 ifFalse: [ '' ]) ]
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
	"Some functions take the current item when they have no argument. Some only look at the name of the element."

	| rest |
	(arguments isEmpty and: [ #( 'string' 'string-length' 'normalize-space' 'number' 'root' ) includes: name ]) ifTrue: [ ^ true ].
	rest := (#( 'name' 'local-name' 'namespace-uri' 'node-name' 'in-scope-prefixes' 'resolve-QName' 'namespace-uri-for-prefix' )
		         includes: name)
		        ifTrue: [ arguments reject: [ :each | each isContextItem ] ]
		        ifFalse: [ arguments ].
	^ rest anySatisfy: [ :each | each needsContent ]
]

{ #category : 'accessing' }
XSFunctionCall >> parts [

	^ arguments
]

{ #category : 'regular expressions' }
XSFunctionCall >> regexFor: aString flags: anotherString [
	"Answer the regular expression for the function matches. I keep the last one, because the pattern is nearly always the same."

	regexSource = aString ifTrue: [ ^ regex ].
	anotherString ifNotEmpty: [ XSUnsupportedExpression signalFor: 'the flags of the function matches' ].
	regex := XSExpressionRegex on: aString.
	regexSource := aString.
	^ regex
]

{ #category : 'private' }
XSFunctionCall >> setName: aString selector: aSelector arguments: aCollection [

	name := aString.
	selector := aSelector.
	arguments := aCollection
]
