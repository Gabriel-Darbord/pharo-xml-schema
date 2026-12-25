Extension { #name : 'XSInvalidSchema' }

{ #category : '*XML-Schema-Tools' }
XSInvalidSchema >> inspectionProblems: aBuilder [
	<inspectorPresentationOrder: 0 title: 'Errors'>

	^ aBuilder instantiate: XSReportPresenter on: (XSReport new
			   problems: problems;
			   yourself)
]
