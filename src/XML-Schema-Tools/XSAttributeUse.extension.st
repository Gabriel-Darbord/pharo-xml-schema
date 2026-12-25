Extension { #name : 'XSAttributeUse' }

{ #category : '*XML-Schema-Tools' }
XSAttributeUse >> inspectorItems [

	^ #(  )
]

{ #category : '*XML-Schema-Tools' }
XSAttributeUse >> inspectorValueLabel [

	^ self constraint
		  ifNil: [ '' ]
		  ifNotNil: [ :found | found inspectorValueLabel ]
]
