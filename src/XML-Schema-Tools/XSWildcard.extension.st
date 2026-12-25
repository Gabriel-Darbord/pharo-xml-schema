Extension { #name : 'XSWildcard' }

{ #category : '*XML-Schema-Tools' }
XSWildcard >> inspectorItems [

	^ #(  )
]

{ #category : '*XML-Schema-Tools' }
XSWildcard >> inspectorValueLabel [

	^ String streamContents: [ :stream | stream << constraint label << ', ' << processContents ]
]
