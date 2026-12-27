"
I read schema documents, with all that they include, import, redefine and override, and build a schema from them.
	(XSSchemaLoader version: '1.1')
		locator: XSFileLocator new;
		loadAt: 'file:///schemas/order.xsd';
		schema
My version says which rules hold. Without one, I follow XML Schema 1.0.
I find documents through my locator, see XSLocator. A document that cannot be found is no error, as the standard says. But a reference to a component that is missing then is one. My message schema signals XSInvalidSchema with all problems.
"
Class {
	#name : 'XSSchemaLoader',
	#superclass : 'Object',
	#instVars : [
		'locator',
		'documents',
		'contents',
		'definitions',
		'problems',
		'version'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
XSSchemaLoader class >> version: aString [
	"Answer a loader for the version '1.0' or '1.1' of the standard."

	^ self new
		  version: (XSVersion named: aString);
		  yourself
]

{ #category : 'private' }
XSSchemaLoader >> addChild: aNode of: aDocument [

	| kind |
	(#( 'include' 'override' ) includes: aNode localName) ifTrue: [ ^ self include: aNode in: aDocument ].
	aNode localName = 'import' ifTrue: [ ^ self import: aNode in: aDocument ].
	aNode localName = 'redefine' ifTrue: [ ^ self redefine: aNode in: aDocument ].
	kind := self kindOf: aNode.
	(kind isNil or: [ (aNode has: 'name') not ]) ifFalse: [ self define: kind for: aNode in: aDocument ].
	self defineIdentityConstraintsIn: aNode of: aDocument
]

{ #category : 'private' }
XSSchemaLoader >> addDocument: aNode at: aString namespace: aNamespace [

	^ self
		  addDocument: aNode
		  at: aString
		  namespace: aNamespace
		  overrides: Dictionary new
]

{ #category : 'reading' }
XSSchemaLoader >> addDocument: aNode at: aString namespace: aNamespace overrides: aDictionary [
	"The elements of aDictionary stand in the place of the definitions in aNode with the same names, see XSSchemaDocument>>overrides."

	| document |
	document := documents add: (XSSchemaDocument new
			             uri: aString;
			             root: aNode;
			             targetNamespace: aNamespace;
			             isChameleon: (aNamespace isNotEmpty and: [ (aNode has: 'targetNamespace') not ]);
			             overrides: aDictionary;
			             yourself).
	aDictionary ifNotEmpty: [ self replaceIn: aNode with: aDictionary ].
	version grammar check: aNode ifInvalid: [ :node :rule :reason | self problem: rule reason: reason node: node ].
	(aNode at: 'targetNamespace') = '' ifTrue: [
		self
			problem: 'sch-props-correct.1'
			reason: 'The empty string is no target namespace. Leave the attribute out instead'
			node: aNode ].
	aNode isSchemaElement ifTrue: [ aNode children do: [ :each | self addChild: each of: document ] ].
	^ document
]

{ #category : 'private' }
XSSchemaLoader >> contentsAt: aString namespace: aNamespace [

	^ contents at: aString ifAbsentPut: [ locator contentsAt: aString namespace: aNamespace ]
]

{ #category : 'private' }
XSSchemaLoader >> define: aKind for: aNode in: aDocument [

	| name definition known |
	name := aDocument nameFor: (aNode at: 'name' ifAbsent: [ ^ self ]).
	(aKind = 'type' and: [ version builtInTypes defines: name ]) ifTrue: [ ^ self ].
	known := definitions at: aKind ifAbsentPut: [ Dictionary new ].
	((known includesKey: name) and: [ (known at: name) node isSameAs: aNode ]) ifTrue: [ ^ self ].
	(known includesKey: name) ifTrue: [
			^ self
				  problem: 'sch-props-correct.2'
				  reason: ('There are two definitions of the {1} {2}' format: {
							   aKind.
							   name })
				  node: aNode ].
	definition := XSDefinition new
		              kind: aKind;
		              name: name;
		              node: aNode;
		              document: aDocument;
		              yourself.
	known at: name put: definition
]

{ #category : 'private' }
XSSchemaLoader >> defineIdentityConstraintsIn: aNode of: aDocument [
	"The names of keys count for the whole schema, although the keys stand deep in other definitions."

	aNode withContentsDo: [ :each |
		(#( 'key' 'keyref' 'unique' ) includes: each localName) ifTrue: [ self define: 'identityConstraint' for: each in: aDocument ] ]
]

{ #category : 'private' }
XSSchemaLoader >> documentAt: aString namespace: aNamespace [

	^ self documentAt: aString namespace: aNamespace overrides: Dictionary new
]

{ #category : 'reading' }
XSSchemaLoader >> documentAt: aString namespace: aNamespace overrides: aDictionary [
	"Answer the document that I read already, or nil. The same address can be written in several ways, with a space or with %20."

	| address |
	aString ifNil: [ ^ nil ].
	address := (XSUri from: aString) normalized asString.
	^ documents
		  detect: [ :each |
		  each targetNamespace = aNamespace and: [ (each isAt: address) and: [ each hasSameOverridesAs: aDictionary ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
XSSchemaLoader >> documents [

	^ documents
]

{ #category : 'including' }
XSSchemaLoader >> import: aNode in: aDocument [

	| namespace location uri root |
	namespace := aNode at: 'namespace' ifAbsent: [ '' ].
	namespace = aDocument targetNamespace ifTrue: [
			^ self
				  problem: (namespace isEmpty
						   ifTrue: [ 'src-import.1.2' ]
						   ifFalse: [ 'src-import.1.1' ])
				  reason: 'An import needs another namespace than the target namespace of its document'
				  node: aNode ].
	aDocument imports add: namespace.
	location := (aNode at: 'schemaLocation') ifNil: [ (locator locationFor: namespace) ifNil: [ ^ self ] ].
	uri := XSUri resolve: location against: aNode base.
	(self documentAt: uri namespace: namespace) ifNotNil: [ ^ self ].
	root := (self
		         rootAt: uri
		         namespace: namespace
		         for: aNode
		         rule: 'src-import.2') ifNil: [ ^ self ].
	(root at: 'targetNamespace' ifAbsent: [ '' ]) = namespace ifFalse: [
			^ self
				  problem: (namespace isEmpty
						   ifTrue: [ 'src-import.3.2' ]
						   ifFalse: [ 'src-import.3.1' ])
				  reason: 'The imported document has another target namespace than the import'
				  node: aNode ].
	self addDocument: root at: uri namespace: namespace
]

{ #category : 'including' }
XSSchemaLoader >> include: aNode in: aDocument [
	"Read the document that aNode includes, redefines or overrides, and answer it. Answer nil when it cannot be found."

	| uri document overrides |
	uri := XSUri resolve: (aNode at: 'schemaLocation' ifAbsent: [ ^ nil ]) against: aNode base.
	overrides := self overridesOf: aNode in: aDocument.
	document := self documentAt: uri namespace: aDocument targetNamespace overrides: overrides.
	document ifNil: [
			document := self
				            readIncluded: uri
				            for: aNode
				            in: aDocument
				            overrides: overrides ].
	document ifNotNil: [ aDocument included add: document ].
	^ document
]

{ #category : 'initialization' }
XSSchemaLoader >> initialize [

	super initialize.
	version := XSVersion default.
	locator := XSLocator new.
	documents := OrderedCollection new.
	contents := Dictionary new.
	definitions := Dictionary new.
	problems := OrderedCollection new
]

{ #category : 'private' }
XSSchemaLoader >> kindOf: aNode [
	"Answer the kind of component that aNode defines, or nil. Simple and complex types share their names."

	(#( 'simpleType' 'complexType' ) includes: aNode localName) ifTrue: [ ^ 'type' ].
	^ (#( 'element' 'attribute' 'group' 'attributeGroup' 'notation' ) includes: aNode localName) ifTrue: [ aNode localName ]
]

{ #category : 'loading' }
XSSchemaLoader >> load: aSource at: aString [
	"Read the schema document in aSource: a string, bytes or a stream. aString is its address, or nil. Locations in it are relative to it."

	| root namespace |
	root := (self read: aSource at: aString) ifNil: [ ^ self ].
	namespace := root at: 'targetNamespace' ifAbsent: [ '' ].
	(self documentAt: aString namespace: namespace) ifNil: [ self addDocument: root at: aString namespace: namespace ]
]

{ #category : 'loading' }
XSSchemaLoader >> loadAt: aString [
	"Read the schema document at the address aString."

	self loadAt: aString namespace: nil
]

{ #category : 'loading' }
XSSchemaLoader >> loadAt: aString namespace: aNamespace [
	"Read the schema document at the address aString, for the components of aNamespace."

	| source |
	source := (self contentsAt: aString namespace: aNamespace) ifNil: [
			          problems add: ((XSProblem rule: 'schema_reference' reason: 'The schema document cannot be found')
					           uri: aString;
					           yourself).
			          ^ self ].
	self load: source at: aString
]

{ #category : 'loading' }
XSSchemaLoader >> loadFile: aFileReference [
	"Read the schema document in a file, through my locator. The files that it names are in the same file system. I tell files apart by their paths, so take one loader for each file system."

	self locate: aFileReference during: [ :address | self loadAt: address ]
]

{ #category : 'loading' }
XSSchemaLoader >> loadHint: aLocation for: aNamespace at: aString [

	| uri source root |
	uri := XSUri resolve: aLocation against: aString.
	source := (self contentsAt: uri namespace: aNamespace) ifNil: [ ^ self ].
	root := (self read: source at: uri) ifNil: [ ^ self ].
	(root at: 'targetNamespace' ifAbsent: [ '' ]) = aNamespace ifTrue: [ self addDocument: root at: uri namespace: aNamespace ]
]

{ #category : 'loading' }
XSSchemaLoader >> loadHintsIn: aSource at: aString [
	"Read the schema documents that an XML document names in xsi:schemaLocation and xsi:noNamespaceSchemaLocation. aString is the address of the document. The first hint for a namespace counts, and a namespace that I know already needs none. A hint that leads to nothing is no error.
	Call this only for documents that you trust to name their own schema."

	| handler hints |
	handler := XSHintHandler read: aSource.
	hints := handler hints.
	version allowsLateHints
		ifTrue: [ hints := hints , handler lateHints ]
		ifFalse: [ handler problems do: [ :each | problems add: (each uri: aString) ] ].
	hints do: [ :each |
			(documents anySatisfy: [ :document | document targetNamespace = each key ]) ifFalse: [
				self loadHint: each value for: each key at: aString ] ]
]

{ #category : 'loading' }
XSSchemaLoader >> loadHintsInFile: aFileReference [
	"Read the schema documents that the XML document in a file names, see loadHintsIn:at:."

	self
		locate: aFileReference
		during: [ :address | self loadHintsIn: (aFileReference binaryReadStreamDo: [ :stream | stream upToEnd ]) at: address ]
]

{ #category : 'private' }
XSSchemaLoader >> locate: aFileReference during: aBlock [
	"Evaluate aBlock with the address of a file. An address does not tell the file system, so my locator looks in the one of the file meanwhile."

	| own |
	own := locator.
	locator := own forFilesIn: aFileReference asFileReference fileSystem.
	[ aBlock value: (XSUri forFile: aFileReference) asString ] ensure: [ locator := own ]
]

{ #category : 'accessing' }
XSSchemaLoader >> locator [

	^ locator
]

{ #category : 'accessing' }
XSSchemaLoader >> locator: anObject [

	locator := anObject
]

{ #category : 'overriding' }
XSSchemaLoader >> overrideKeyOf: aNode [

	^ {
		  (self kindOf: aNode).
		  (aNode at: 'name') }
]

{ #category : 'overriding' }
XSSchemaLoader >> overridesOf: aNode in: aDocument [
	"Answer what replaces the definitions of the document that aNode names. An override also passes on what was already replaced in aDocument, and that counts more than its own elements."

	| result |
	aNode localName = 'redefine' ifTrue: [ ^ Dictionary new ].
	aNode localName = 'include' ifTrue: [ ^ aDocument overrides ].
	result := Dictionary new.
	aNode contents do: [ :each |
			| key |
			key := self overrideKeyOf: each.
			(result includesKey: key) ifTrue: [
				self problem: 'sch-props-correct.2' reason: ('The override has two definitions of the {1} {2}' format: key) node: each ].
			result at: key put: each ].
	result addAll: aDocument overrides.
	^ result
]

{ #category : 'reading' }
XSSchemaLoader >> prepare: aNode [
	"Leave out the elements that are not for my version, before any rule looks at the document."

	version prepare: aNode ifInvalid: [ :node :reason | self problem: 'src-cip' reason: reason node: node ].
	^ aNode
]

{ #category : 'private' }
XSSchemaLoader >> problem: aRule reason: aString node: aNode [

	problems add: (XSProblem rule: aRule reason: aString node: aNode)
]

{ #category : 'accessing' }
XSSchemaLoader >> problems [

	^ problems
]

{ #category : 'private' }
XSSchemaLoader >> read: aSource at: aString [
	"Answer the root of the document, or nil when it cannot be read."

	^ [ self prepare: (XSNodeReader read: aSource) ]
		  on: XMLException , ZnCharacterEncodingError
		  do: [ :error |
				  problems add: ((XSProblem rule: 'schema_reference' reason: 'The schema document is not well-formed: ' , error messageText)
						   uri: aString;
						   yourself).
				  nil ]
]

{ #category : 'reading' }
XSSchemaLoader >> readIncluded: aString for: aNode in: aDocument overrides: aDictionary [

	| root rule |
	root := self
		        rootAt: aString
		        namespace: aDocument targetNamespace
		        for: aNode
		        rule: (rule := 'src-' , aNode localName).
	root ifNil: [ ^ nil ].
	((root has: 'targetNamespace') not or: [ (root at: 'targetNamespace') = aDocument targetNamespace ]) ifFalse: [
			self
				problem: rule , (rule = 'src-redefine'
						 ifTrue: [ '.3.1' ]
						 ifFalse: [ '.2.1' ])
				reason: 'The document has another target namespace than the one that names it'
				node: aNode.
			^ nil ].
	^ self
		  addDocument: root
		  at: aString
		  namespace: aDocument targetNamespace
		  overrides: aDictionary
]

{ #category : 'including' }
XSSchemaLoader >> redefine: aNode from: aCollection in: aDocument [
	"Put a definition in the place of the one that a document of aCollection has."

	| kind known original |
	kind := self kindOf: aNode.
	known := definitions at: kind ifAbsentPut: [ Dictionary new ].
	original := known removeKey: (aDocument nameFor: (aNode at: 'name' ifAbsent: [ ^ self ])) ifAbsent: [ nil ].
	(original isNil or: [ (aCollection includes: original document) not ]) ifTrue: [
			^ self
				  problem: 'src-redefine'
				  reason: ('The document to redefine does not define the {1} {2}' format: {
							   kind.
							   (aNode at: 'name') })
				  node: aNode ].
	self define: kind for: aNode in: aDocument.
	(known at: original name) original: original.
	self defineIdentityConstraintsIn: aNode of: aDocument
]

{ #category : 'including' }
XSSchemaLoader >> redefine: aNode in: aDocument [

	| document closure |
	document := self include: aNode in: aDocument.
	aNode contents ifEmpty: [ ^ self ].
	document ifNil: [ ^ self problem: 'src-redefine.2' reason: 'The document to redefine cannot be found' node: aNode ].
	closure := document closure.
	aNode contents do: [ :each | self redefine: each from: closure in: aDocument ]
]

{ #category : 'overriding' }
XSSchemaLoader >> replaceIn: aNode with: aDictionary [

	aNode replaceChildren: [ :each |
			each localName = 'redefine' ifTrue: [ self replaceIn: each with: aDictionary ].
			(aDictionary at: (self overrideKeyOf: each) ifAbsent: [ nil ]) ifNil: [ each ] ifNotNil: [ :own | own copyForOverride ] ]
]

{ #category : 'including' }
XSSchemaLoader >> rootAt: aString namespace: aNamespace for: aNode rule: aRule [
	"Answer the root of a schema document that aNode names, or nil. It is no error when nothing is found. But what is found has to be a schema document."

	| source root count |
	source := (self contentsAt: aString namespace: aNamespace) ifNil: [ ^ nil ].
	count := problems size.
	root := self read: source at: aString.
	(root isNil or: [ root name ~= (XSName schema: 'schema') ]) ifTrue: [
			problems size = count ifTrue: [ self problem: aRule , '.1' reason: 'The document found is no schema document' node: aNode ].
			^ nil ].
	^ root
]

{ #category : 'accessing' }
XSSchemaLoader >> schema [
	"Answer the schema of all documents that I have read. Signal XSInvalidSchema when a rule is broken."

	| schema |
	problems ifEmpty: [
			schema := version builderClass new
				          definitions: definitions problems: problems;
				          build ].
	problems ifNotEmpty: [ XSInvalidSchema signalProblems: problems asArray ].
	^ schema
		  documents: documents;
		  yourself
]

{ #category : 'accessing' }
XSSchemaLoader >> version [

	^ version
]

{ #category : 'initialization' }
XSSchemaLoader >> version: anXSVersion [

	version := anXSVersion
]
