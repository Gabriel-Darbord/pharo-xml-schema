Extension { #name : 'XSDeclaration' }

{ #category : '*XML-Schema-Tools' }
XSDeclaration >> inspectorItems [

	^ self type inspectorItems
]

{ #category : '*XML-Schema-Tools' }
XSDeclaration >> inspectorValueLabel [

	^ constraint ifNil: [ '' ] ifNotNil: [ constraint inspectorValueLabel ]
]
