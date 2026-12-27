Extension { #name : 'XSTypeAlternative' }

{ #category : '*XML-Schema-Tools' }
XSTypeAlternative >> inspectorItems [

	^ type inspectorItems
]

{ #category : '*XML-Schema-Tools' }
XSTypeAlternative >> inspectorValueLabel [

	^ condition ifNil: [ 'otherwise' ] ifNotNil: [ 'if ' , condition source ]
]
