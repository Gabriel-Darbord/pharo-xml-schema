"
I am an XPath expression of a schema of version 1.1: the condition of an assertion or of a type alternative. The namespaces at its place in the schema give the meaning of its prefixes.

I am checked when I am made. XSInvalidExpression tells that I am wrong, and XSUnsupportedExpression that I am correct but use something that this library does not support.

(XSExpression value: '(1 to 4)[. mod 2 = 0]' in: XSNamespaceContext new) collect: [ :each | each string ]
"
Class {
	#name : 'XSExpression',
	#superclass : 'Object',
	#instVars : [
		'source',
		'context',
		'node'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSExpression class >> on: aString in: aContext [
	"Answer an expression that has no variable."

	^ self on: aString in: aContext variables: #(  )
]

{ #category : 'instance creation' }
XSExpression class >> on: aString in: aContext variables: aCollection [

	^ self new setSource: aString context: aContext variables: aCollection
]

{ #category : 'evaluating' }
XSExpression class >> value: aString in: aContext [
	"Answer the items of an expression without a current item."

	^ (self on: aString in: aContext) itemsAt: nil variables: Dictionary new
]

{ #category : 'accessing' }
XSExpression >> context [

	^ context
]

{ #category : 'evaluating' }
XSExpression >> focusAt: aNode variables: aDictionary [

	^ XSFocus on: aNode variables: aDictionary evaluation: XSEvaluation new
]

{ #category : 'testing' }
XSExpression >> isInAlternativeProfile [
	"Answer whether I can be the condition of a type alternative."

	^ node isInAlternativeProfile
]

{ #category : 'comparing' }
XSExpression >> isSameAs: anExpression [
	"Answer whether both are written in the same way and at places with the same namespaces. This is what the standard asks for at least, except for spaces around the expression."

	^ source trimBoth = anExpression source trimBoth and: [
		  context namespaces = anExpression context namespaces and: [ context elementNamespace = anExpression context elementNamespace ] ]
]

{ #category : 'evaluating' }
XSExpression >> isTrueAt: aNode variables: aDictionary [
	"Answer my value as a condition. The argument aNode is the current item, or nil when there is none."

	^ node isTrueIn: (self focusAt: aNode variables: aDictionary)
]

{ #category : 'evaluating' }
XSExpression >> itemsAt: aNode variables: aDictionary [

	^ node itemsIn: (self focusAt: aNode variables: aDictionary)
]

{ #category : 'testing' }
XSExpression >> needsContent [
	"Answer whether my value may depend on what is inside of the element that I am evaluated for."

	^ node needsContent
]

{ #category : 'printing' }
XSExpression >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: source;
		nextPut: $)
]

{ #category : 'private' }
XSExpression >> setSource: aString context: aContext variables: aCollection [

	source := aString.
	context := aContext.
	node := XSExpressionParser new parse: aString in: aContext variables: aCollection
]

{ #category : 'accessing' }
XSExpression >> source [

	^ source
]

{ #category : 'evaluating' }
XSExpression >> testAt: aNode variables: aDictionary ifFailed: aBlock [
	"Do nothing when I am true. Give the outcome to aBlock when I am false or an error, or when my value stays unknown. The first argument is then nil, or the rule of a problem that leaves something open."

	[ (self isTrueAt: aNode variables: aDictionary) ifFalse: [ aBlock value: nil value: 'it is false' ] ]
		on: XSExpressionProblem
		do: [ :problem | problem return: (aBlock value: problem openRule value: problem sentence) ]
]
