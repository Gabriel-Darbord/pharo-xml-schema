Extension { #name : 'XSModelGroup' }

{ #category : '*XML-Schema-Tools' }
XSModelGroup >> inspectorItems [

	^ particles collect: [ :each | XSSchemaItem forParticle: each ]
]

{ #category : '*XML-Schema-Tools' }
XSModelGroup >> inspectorValueLabel [

	^ ''
]
