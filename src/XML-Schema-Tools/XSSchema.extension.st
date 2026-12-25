Extension { #name : 'XSSchema' }

{ #category : '*XML-Schema-Tools' }
XSSchema >> inspectionAttributes: aBuilder [
	<inspectorPresentationOrder: 2 title: 'Attributes'>

	^ XSSchemaItem tableFor: (XSSchemaItem sorted: attributes by: [ :each | XSSchemaItem forAttribute: each ]) in: aBuilder
]

{ #category : '*XML-Schema-Tools' }
XSSchema >> inspectionAttributesContext: aContext [

	aContext active: attributes isEmpty not
]

{ #category : '*XML-Schema-Tools' }
XSSchema >> inspectionElements: aBuilder [
	<inspectorPresentationOrder: 0 title: 'Elements'>

	^ XSSchemaItem tableFor: (XSSchemaItem sorted: elements by: [ :each | XSSchemaItem forElement: each ]) in: aBuilder
]

{ #category : '*XML-Schema-Tools' }
XSSchema >> inspectionTypes: aBuilder [
	<inspectorPresentationOrder: 1 title: 'Types'>

	^ XSSchemaItem tableFor: (XSSchemaItem sorted: types by: [ :each | XSSchemaItem forType: each ]) in: aBuilder
]
