"
I am a choice between two expressions: if (@a) then 1 else 2. Only the chosen one is evaluated.
"
Class {
	#name : 'XSConditionalNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'condition',
		'consequence',
		'alternative'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSConditionalNode class >> if: aNode then: anotherNode else: aThirdNode [

	^ self new setCondition: aNode consequence: anotherNode alternative: aThirdNode
]

{ #category : 'evaluating' }
XSConditionalNode >> evaluateIn: aFocus [

	^ ((condition isTrueIn: aFocus)
		   ifTrue: [ consequence ]
		   ifFalse: [ alternative ]) itemsIn: aFocus
]

{ #category : 'accessing' }
XSConditionalNode >> parts [

	^ {
		  condition.
		  consequence.
		  alternative }
]

{ #category : 'private' }
XSConditionalNode >> setCondition: aNode consequence: anotherNode alternative: aThirdNode [

	condition := aNode.
	consequence := anotherNode.
	alternative := aThirdNode
]
