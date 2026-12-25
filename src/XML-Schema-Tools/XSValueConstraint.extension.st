Extension { #name : 'XSValueConstraint' }

{ #category : '*XML-Schema-Tools' }
XSValueConstraint >> inspectorValueLabel [

	^ (isFixed
		   ifTrue: [ 'fixed ' ]
		   ifFalse: [ 'default ' ]) , lexical
]
