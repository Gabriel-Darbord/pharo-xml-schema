Extension { #name : 'XSReport' }

{ #category : '*XML-Schema-Tools' }
XSReport >> inspectionProblems: aBuilder [
	<inspectorPresentationOrder: 0 title: 'Errors'>

	^ aBuilder instantiate: XSReportPresenter on: self
]
