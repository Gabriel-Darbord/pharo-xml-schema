"
I write the result of an XSSuiteRun for people: the figures for each contributor, the tests with another answer and their explanations, and the tests that are set apart.

	(XSSuiteReport on: (XSSuiteRun on: suite) run) contents
"
Class {
	#name : 'XSSuiteReport',
	#superclass : 'Object',
	#instVars : [
		'run'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'instance creation' }
XSSuiteReport class >> on: aSuiteRun [

	^ self new
		  run: aSuiteRun;
		  yourself
]

{ #category : 'writing' }
XSSuiteReport >> apart [
	"The tests that do not count, one line for each reason and test set, as plain text."

	^ String streamContents: [ :stream |
			  (self group: (run cases select: [ :each | each isApart ]) by: [ :each | each reasonApart ]) do: [ :reason |
					  (stream << '# ' << reason key << ' (' << reason value size asString)
						  << ' tests)';
						  lf;
						  lf.
					  (self group: reason value by: [ :each | each set ]) do: [ :set |
							  stream << set key << ':'.
							  set value do: [ :each |
									  stream << ' ' << each name.
									  each isSchema ifTrue: [ stream << '(schema)' ] ].
							  stream lf ].
					  stream lf ] ]
]

{ #category : 'writing' }
XSSuiteReport >> contents [
	"The figures and the explained differences, as Markdown."

	^ String streamContents: [ :stream |
			  stream
				  << '# Results of the test suite of the W3C';
				  lf;
				  lf;
				  << 'The tests write this page, see [conformance](conformance.md). Do not change it by hand.';
				  lf;
				  lf.
			  self writeFiguresOn: stream.
			  self writeDifferencesOn: stream ]
]

{ #category : 'private' }
XSSuiteReport >> expectedIn: aCollection [

	^ aCollection count: [ :each | run isExpected: each ]
]

{ #category : 'private' }
XSSuiteReport >> group: aCollection by: aBlock [
	"Answer associations of each value of aBlock with its elements, sorted by the value."

	^ (aCollection groupedBy: aBlock) associations sorted: [ :a :b | a key <= b key ]
]

{ #category : 'private' }
XSSuiteReport >> row: anArray on: aStream [

	aStream << '|'.
	anArray do: [ :each | aStream << ' ' << each asString << ' |' ].
	aStream lf
]

{ #category : 'accessing' }
XSSuiteReport >> run: aSuiteRun [

	run := aSuiteRun
]

{ #category : 'private' }
XSSuiteReport >> share: aNumber of: aTotal [
	"Round down, so that only a full share reads as 100.00 %."

	aTotal = 0 ifTrue: [ ^ '-' ].
	^ (aNumber * 10000 // aTotal / 100 printShowingDecimalPlaces: 2) , ' %'
]

{ #category : 'private' }
XSSuiteReport >> writeDifference: aCase on: aStream [

	(aStream << '- `' << aCase key << '`: expected ' << aCase expected << ', here ')
		<< (run answers at: aCase);
		lf
]

{ #category : 'private' }
XSSuiteReport >> writeDifferencesOn: aStream [

	(self group: run differences by: [ :each | (XSSuiteExplanation for: each) ifNil: [ '' ] ifNotNil: [ :found | found rule ] ]) do: [
			:each |
			(aStream << '## ')
				<< (each key ifEmpty: [ 'Without an explanation' ]);
				lf;
				lf.
			(XSSuiteExplanation for: each value first) ifNotNil: [ :found |
					(aStream << '> ')
						<< found sentence;
						lf;
						lf;
						<< found reason;
						lf;
						lf ].
			each value do: [ :case | self writeDifference: case on: aStream ].
			aStream lf ]
]

{ #category : 'private' }
XSSuiteReport >> writeFigures: aCollection named: aString on: aStream [

	| schemas documents |
	schemas := aCollection select: [ :each | each isSchema ].
	documents := aCollection reject: [ :each | each isSchema ].
	self
		row: {
				aString.
				schemas size.
				(self expectedIn: schemas).
				documents size.
				(self expectedIn: documents).
				(self share: (self expectedIn: aCollection) of: aCollection size) }
		on: aStream
]

{ #category : 'private' }
XSSuiteReport >> writeFiguresOn: aStream [

	| done |
	done := run cases select: [ :each | run answers includesKey: each ].
	self row: #( 'Contributor' 'Schema tests' 'As expected' 'Document tests' 'As expected' 'Share' ) on: aStream.
	self row: #( '---' '---:' '---:' '---:' '---:' '---:' ) on: aStream.
	(self group: done by: [ :each | each contributor ]) do: [ :each | self writeFigures: each value named: each key on: aStream ].
	self writeFigures: done named: '**All**' on: aStream.
	aStream lf
]

{ #category : 'accessing' }
XSSuiteReport >> writeIn: aDirectory [
	"Write the figures and the explained differences into one file, and the tests that do not count into another."

	(aDirectory / 'conformance-results.md')
		ensureDelete;
		writeStreamDo: [ :stream | stream << self contents ].
	(aDirectory / 'conformance-apart.txt')
		ensureDelete;
		writeStreamDo: [ :stream | stream << self apart ]
]
