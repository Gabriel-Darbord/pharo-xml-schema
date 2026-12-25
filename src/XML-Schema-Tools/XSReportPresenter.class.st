"
I show a report in the inspector: a list of the errors, and under it the text of the document at the error that is selected.

	(schema validate: '<total>x</total>') inspect
"
Class {
	#name : 'XSReportPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'report',
		'table',
		'text'
	],
	#category : 'XML-Schema-Tools',
	#package : 'XML-Schema-Tools'
}

{ #category : 'layout' }
XSReportPresenter >> defaultLayout [

	report source ifNil: [
			^ SpBoxLayout newTopToBottom
				  add: table;
				  yourself ].
	^ SpPanedLayout newTopToBottom
		  positionOfSlider: 40 percent;
		  add: table;
		  add: text;
		  yourself
]

{ #category : 'initialization' }
XSReportPresenter >> initializePresenters [

	table := self newTable
		         beResizable;
		         addColumn: ((SpStringTableColumn title: 'Line' evaluated: [ :each | self labelOf: each line ])
				          width: 60;
				          yourself);
		         addColumn: ((SpStringTableColumn title: 'Column' evaluated: [ :each | self labelOf: each column ])
				          width: 60;
				          yourself);
		         addColumn: ((SpStringTableColumn title: 'Rule' evaluated: [ :each | each rule ])
				          width: 180;
				          yourself);
		         addColumn: (SpStringTableColumn title: 'Reason' evaluated: [ :each | each reason ]);
		         addColumn: (SpStringTableColumn title: 'Place' evaluated: [ :each | self placeOf: each ]);
		         items: report problems;
		         whenSelectionChangedDo: [ :selection | selection selectedItem ifNotNil: [ :problem | self show: problem ] ];
		         yourself.
	text := self newCode
		        withoutSyntaxHighlight;
		        beNotEditable;
		        yourself.
	report problems
		ifEmpty: [ text text: 'The document has no errors.' ]
		ifNotEmpty: [ :problems | table selectItem: problems first ]
]

{ #category : 'private' }
XSReportPresenter >> labelOf: anInteger [
	"The errors of a tree have no line and no column."

	^ anInteger ifNil: [ '' ] ifNotNil: [ anInteger printString ]
]

{ #category : 'private' }
XSReportPresenter >> mark: aProblem at: anInterval [

	text addTextSegmentDecoration: (SpTextPresenterDecorator forHighlight
			 interval: (anInterval first to: anInterval last + 1);
			 title: aProblem reason;
			 highlightColor: (Color red alpha: 0.2);
			 yourself)
]

{ #category : 'private' }
XSReportPresenter >> placeOf: aProblem [
	"An error in a document has a path, and one in a schema the address of the schema document."

	^ aProblem path ifNil: [ aProblem uri ifNil: [ '' ] ]
]

{ #category : 'accessing - model' }
XSReportPresenter >> setModelBeforeInitialization: aReport [

	report := aReport
]

{ #category : 'presenting' }
XSReportPresenter >> show: aProblem [
	"Show the text around aProblem and select its place. The other errors there are marked too. The presenter counts lines from one, so numbers would be wrong when the text starts further down."

	| excerpt |
	excerpt := XSExcerpt of: report source around: aProblem.
	excerpt firstLine = 1
		ifTrue: [ text withLineNumbers ]
		ifFalse: [ text withoutLineNumbers ].
	text
		removeAllTextSegmentDecorations;
		text: excerpt text.
	report problems select: [ :each | excerpt includes: each ] thenDo: [ :each | self mark: each at: (excerpt intervalOf: each) ].
	excerpt isEmpty ifFalse: [ text selectionInterval: (excerpt intervalOf: aProblem) ]
]
