Extension { #name : 'XSSimpleType' }

{ #category : '*XML-Schema-Tools' }
XSSimpleType >> inspectorValueLabel [
	"Only the facets that I add to my base type."

	| inherited |
	inherited := self baseType isSimpleType
		             ifTrue: [ self baseType facets ]
		             ifFalse: [ #(  ) ].
	^ String streamContents: [ :stream |
			  (self facets reject: [ :each | inherited includes: each ])
				  do: [ :each | stream << each name << ' ' << each displayValue ]
				  separatedBy: [ stream << ', ' ] ]
]
