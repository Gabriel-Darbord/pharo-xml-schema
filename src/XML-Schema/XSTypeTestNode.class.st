"
I ask whether a sequence is of a type: $value instance of xs:date+.
"
Class {
	#name : 'XSTypeTestNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'operand',
		'sequenceType'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSTypeTestNode class >> on: aNode type: aSequenceType [

	^ self new setOperand: aNode type: aSequenceType
]

{ #category : 'evaluating' }
XSTypeTestNode >> evaluateIn: aFocus [

	^ { (XSSimpleValue boolean: (sequenceType matches: (operand itemsIn: aFocus))) }
]

{ #category : 'accessing' }
XSTypeTestNode >> parts [

	^ { operand }
]

{ #category : 'private' }
XSTypeTestNode >> setOperand: aNode type: aSequenceType [

	operand := aNode.
	sequenceType := aSequenceType
]
