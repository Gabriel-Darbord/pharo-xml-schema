Extension { #name : 'XSComplexType' }

{ #category : '*XML-Schema-Tools' }
XSComplexType >> inspectionContent: aBuilder [
	<inspectorPresentationOrder: 0 title: 'Content'>

	^ XSSchemaItem tableFor: self inspectorItems in: aBuilder
]

{ #category : '*XML-Schema-Tools' }
XSComplexType >> inspectorItems [

	| items |
	items := attributeUses values asOrderedCollection collect: [ :each | XSSchemaItem forAttributeUse: each ].
	attributeWildcard ifNotNil: [ :wildcard | items add: (XSSchemaItem forAttributeWildcard: wildcard) ].
	particle ifNotNil: [ items add: (XSSchemaItem forParticle: particle) ].
	^ items
]

{ #category : '*XML-Schema-Tools' }
XSComplexType >> inspectorValueLabel [

	simpleContent ifNotNil: [ ^ simpleContent inspectorValueLabel ].
	^ isMixed
		  ifTrue: [ 'text and elements' ]
		  ifFalse: [ '' ]
]
