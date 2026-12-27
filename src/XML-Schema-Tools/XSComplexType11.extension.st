Extension { #name : 'XSComplexType11' }

{ #category : '*XML-Schema-Tools' }
XSComplexType11 >> inspectorItems [

	| items |
	items := super inspectorItems asOrderedCollection.
	openContent ifNotNil: [ :open | items add: (XSSchemaItem forOpenContent: open) ].
	items addAll: (self allAssertions collect: [ :each | XSSchemaItem forAssertion: each ]).
	^ items
]
