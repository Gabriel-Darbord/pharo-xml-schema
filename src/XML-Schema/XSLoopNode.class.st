"
I evaluate an expression once for each item of a sequence and put the results behind each other: for $x in a return $x + 1.
"
Class {
	#name : 'XSLoopNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'variable',
		'domain',
		'body'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSLoopNode class >> variable: aString domain: aNode body: anotherNode [

	^ self new setVariable: aString domain: aNode body: anotherNode
]

{ #category : 'evaluating' }
XSLoopNode >> evaluateIn: aFocus [

	^ Array streamContents: [ :stream |
			  (domain itemsIn: aFocus) do: [ :each |
					  | items |
					  items := body itemsIn: (aFocus bind: variable to: { each }).
					  aFocus charge: items size.
					  stream nextPutAll: items ] ]
]

{ #category : 'accessing' }
XSLoopNode >> parts [

	^ {
		  domain.
		  body }
]

{ #category : 'private' }
XSLoopNode >> setVariable: aString domain: aNode body: anotherNode [

	variable := aString.
	domain := aNode.
	body := anotherNode
]
