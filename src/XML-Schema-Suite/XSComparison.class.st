"
I give the answers of this library for the comparison with Xerces-J and xmllint, see the directory comparison of the repository.

For each set of the directory, such as maven, I read schema.xsd, damage valid documents by chance, and write one line for each document into pharo.txt: valid or invalid, its name, and the first error.

	(XSComparison in: 'work' asFileReference) run
"
Class {
	#name : 'XSComparison',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'seed',
		'count'
	],
	#category : 'XML-Schema-Suite-Comparison',
	#package : 'XML-Schema-Suite',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
XSComparison class >> in: aFileReference [

	^ self new
		  directory: aFileReference;
		  yourself
]

{ #category : 'accessing' }
XSComparison >> count: anInteger [
	"Set how many damaged documents each set gets."

	count := anInteger
]

{ #category : 'running' }
XSComparison >> damageDocumentsOf: aDirectory for: aSchema [

	| sources target |
	sources := self sourcesIn: aDirectory / 'documents' for: aSchema.
	target := (aDirectory / 'damaged') ensureCreateDirectory.
	target deleteAllChildren.
	(aDirectory / 'damages.txt')
		ensureDelete;
		writeStreamDo: [ :list |
				1 to: count do: [ :index |
							| number source damage name |
							number := seed * 100000 + index.
							source := sources at: number \\ sources size + 1.
							damage := XSDamage of: source value seed: number.
							name := (index printPaddedWith: $0 to: 5) , '.xml'.
							target / name binaryWriteStreamDo: [ :stream | stream nextPutAll: damage damagedText asByteArray ].
							list
								<< name;
								tab;
								<< damage description;
								tab;
								<< source key;
								lf ] ]
]

{ #category : 'accessing' }
XSComparison >> directory: aFileReference [

	directory := aFileReference asFileReference
]

{ #category : 'private' }
XSComparison >> documentsIn: aDirectory [
	"Sorted, so that each program writes its answers in the same order."

	^ (aDirectory files select: [ :each | each extension = 'xml' ]) sorted: #basename ascending
]

{ #category : 'initialization' }
XSComparison >> initialize [

	super initialize.
	seed := 1.
	count := 1000
]

{ #category : 'running' }
XSComparison >> run [
	"Make the damaged documents and write my answers for each set."

	self sets do: [ :each |
			| schema |
			schema := self schemaOf: each.
			self damageDocumentsOf: each for: schema.
			self writeAnswersOf: each for: schema ]
]

{ #category : 'private' }
XSComparison >> schemaOf: aDirectory [
	"The schemas of CycloneDX name the one of SPDX by its web address."

	| known |
	known := XSMemoryLocator new.
	(aDirectory / 'spdx.xsd') exists ifTrue: [ known at: 'http://cyclonedx.org/schema/spdx' put: (aDirectory / 'spdx.xsd') contents ].
	^ XSSchemaLoader new
		  locator: (XSFileLocator root: aDirectory) , known;
		  loadAt: (XSUri forFile: aDirectory / 'schema.xsd') asString;
		  schema
]

{ #category : 'accessing' }
XSComparison >> seed: anInteger [
	"The same seed makes the same damages."

	seed := anInteger
]

{ #category : 'accessing' }
XSComparison >> sets [
	"Each directory with a schema is a set."

	^ directory directories select: [ :each | (each / 'schema.xsd') exists ]
]

{ #category : 'private' }
XSComparison >> sourcesIn: aDirectory for: aSchema [
	"Only valid documents are damaged, so that the change is the reason for an error. Large ones are left out to save time. The bytes are taken as characters, so that the encoding stays as it is."

	^ (self documentsIn: aDirectory)
		  select: [ :each | each size < 60000 and: [ (aSchema validateFile: each) isValid ] ]
		  thenCollect: [ :each | each basename -> (each binaryReadStreamDo: [ :stream | stream upToEnd asString ]) ]
]

{ #category : 'private' }
XSComparison >> writeAnswer: aReport for: aString on: aStream [

	aStream
		<< (aReport isValid
				 ifTrue: [ 'valid' ]
				 ifFalse: [ 'invalid' ]);
		tab;
		<< aString.
	aReport isValid ifFalse: [
			aStream
				tab;
				<< (aReport problems first uri: nil) asString ].
	aStream lf
]

{ #category : 'running' }
XSComparison >> writeAnswersOf: aDirectory for: aSchema [

	(aDirectory / 'pharo.txt')
		ensureDelete;
		writeStreamDo: [ :stream |
				#( 'documents' 'damaged' ) do: [ :part |
							(self documentsIn: aDirectory / part) do: [ :file |
										self
											writeAnswer: (aSchema validateFile: file)
											for: ('{1}/{2}/{3}' format: {
															 aDirectory basename.
															 part.
															 file basename })
											on: stream ] ] ]
]
