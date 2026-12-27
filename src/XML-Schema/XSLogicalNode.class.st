"
I am ""and"" or ""or"" between two conditions. When the left one decides, the right one is not evaluated.
"
Class {
	#name : 'XSLogicalNode',
	#superclass : 'XSOperatorNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSLogicalNode >> evaluateIn: aFocus [

	^ { (XSSimpleValue boolean: (self isTrueIn: aFocus)) }
]

{ #category : 'testing' }
XSLogicalNode >> isInAlternativeProfile [

	^ left isInAlternativeProfile and: [ right isInAlternativeProfile ]
]

{ #category : 'evaluating' }
XSLogicalNode >> isTrueIn: aFocus [

	^ operator = 'and'
		  ifTrue: [ (left isTrueIn: aFocus) and: [ right isTrueIn: aFocus ] ]
		  ifFalse: [ (left isTrueIn: aFocus) or: [ right isTrueIn: aFocus ] ]
]
