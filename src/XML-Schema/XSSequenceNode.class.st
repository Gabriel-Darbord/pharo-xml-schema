"
I put sequences behind each other: (1, 2, 3). Without any part I am the empty sequence.
"
Class {
	#name : 'XSSequenceNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'parts'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSSequenceNode class >> parts: aCollection [

	^ self new setParts: aCollection
]

{ #category : 'evaluating' }
XSSequenceNode >> evaluateIn: aFocus [

	^ Array streamContents: [ :stream |
			  parts do: [ :each |
					  | items |
					  items := each itemsIn: aFocus.
					  aFocus charge: items size.
					  stream nextPutAll: items ] ]
]

{ #category : 'accessing' }
XSSequenceNode >> parts [

	^ parts
]

{ #category : 'private' }
XSSequenceNode >> setParts: aCollection [

	parts := aCollection
]
