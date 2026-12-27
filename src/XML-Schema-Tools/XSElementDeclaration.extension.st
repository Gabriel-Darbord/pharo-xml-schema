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

{ #category : '*XML-Schema-Tools' }
XSElementDeclaration >> inspectorItems [
	"With type alternatives I show each of them instead of the content of one type."

	typeTable ifNil: [ ^ super inspectorItems ].
	^ typeTable alternatives , { typeTable default } collect: [ :each | XSSchemaItem forAlternative: each ]
]
