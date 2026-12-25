Extension { #name : 'XSElementDeclaration' }

{ #category : '*XML-Schema-Tools' }
XSElementDeclaration >> inspectionContent: aBuilder [
	<inspectorPresentationOrder: 0 title: 'Content'>

	^ XSSchemaItem tableFor: self inspectorItems in: aBuilder
]

{ #category : '*XML-Schema-Tools' }
XSElementDeclaration >> inspectionContentContext: aContext [

	aContext active: self type isComplexType
]
