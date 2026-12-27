Extension { #name : 'XSOpenContent' }

{ #category : '*XML-Schema-Tools' }
XSOpenContent >> inspectorItems [

	^ #(  )
]

{ #category : '*XML-Schema-Tools' }
XSOpenContent >> inspectorValueLabel [

	^ mode , ', ' , wildcard inspectorValueLabel
]
