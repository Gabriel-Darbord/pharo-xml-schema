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
			  (stream << '# Results of the test suite of the W3C')
				  << self version label;
				  lf;
				  lf;
				  << 'The tests write this page, see [conformance](conformance.md). Do not change it by hand.';
				  lf;
				  lf.
			  self writeFiguresOn: stream.
			  self version earlier ifNotNil: [ :earlier | self writeChangesSince: earlier on: stream ].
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

{ #category : 'accessing' }
XSSuiteReport >> version [

	^ run suite version
]

{ #category : 'private' }
XSSuiteReport >> writeChangesSince: aVersion on: aStream [
	"The figures of the tests that say something about my version only, for each test set."

	aStream << '## Tests that count only for version ' << self version name << String lf << String lf.
	aStream << 'These tests do not count for version ' << aVersion name << '. A row is a test set.' << String lf << String lf.
	self writeSetsOf: run suite newCases on: aStream.
	aStream << '## Tests with another expected answer than for version ' << aVersion name << String lf << String lf.
	self writeSetsOf: run suite changedCases on: aStream.
	aStream << '## Tests that count only for version ' << aVersion name << String lf << String lf.
	run suite goneCases do: [ :each | aStream << '- `' << each << '`' << String lf ].
	aStream lf
]

{ #category : 'private' }
XSSuiteReport >> writeDifference: aCase on: aStream [

	(aStream << '- `' << aCase key << '`: expected ' << aCase expected << ', here ')
		<< (run answers at: aCase);
		lf
]

{ #category : 'private' }
XSSuiteReport >> writeDifferencesOn: aStream [

	(self group: run differences by: [ :each | (run explanationFor: each) ifNil: [ '' ] ifNotNil: [ :found | found rule ] ]) do: [
			:each |
			(aStream << '## ')
				<< (each key ifEmpty: [ 'Without an explanation' ]);
				lf;
				lf.
			(run explanationFor: each value first) ifNotNil: [ :found |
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

	self
		writeTableOf: (run cases select: [ :each | run answers includesKey: each ])
		by: [ :each | each contributor ]
		title: 'Contributor'
		on: aStream
]

{ #category : 'accessing' }
XSSuiteReport >> writeIn: aDirectory [
	"Write the figures and the explained differences into one file, and the tests that do not count into another. Each version has its own files."

	(aDirectory / (self version fileName , '-results.md'))
		ensureDelete;
		writeStreamDo: [ :stream | stream << self contents ].
	(aDirectory / (self version fileName , '-apart.txt'))
		ensureDelete;
		writeStreamDo: [ :stream | stream << self apart ]
]

{ #category : 'private' }
XSSuiteReport >> writeSetsOf: aCollection on: aStream [

	self
		writeTableOf: (aCollection select: [ :each | run answers includesKey: each ])
		by: [ :each | each set ]
		title: 'Test set'
		on: aStream
]

{ #category : 'private' }
XSSuiteReport >> writeTableOf: aCollection by: aBlock title: aString on: aStream [

	self
		row: {
				aString.
				'Schema tests'.
				'As expected'.
				'Document tests'.
				'As expected'.
				'Share' }
		on: aStream.
	self row: #( '---' '---:' '---:' '---:' '---:' '---:' ) on: aStream.
	(self group: aCollection by: aBlock) do: [ :each | self writeFigures: each value named: each key on: aStream ].
	self writeFigures: aCollection named: '**All**' on: aStream.
	aStream lf
]
