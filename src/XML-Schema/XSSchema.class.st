"
I am a schema: the types and the declarations of one or more schema documents, by their names.

	schema := XSSchema fromFile: 'order.xsd' asFileReference.
	schema elementNamed: '{urn:shop}order'.
	schema typeNamed: '{urn:shop}price'.

A name is an XSName or a string in Clark notation, see XSName class>>from:.
"
Class {
	#name : 'XSSchema',
	#superclass : 'Object',
	#instVars : [
		'types',
		'elements',
		'attributes',
		'groups',
		'attributeGroups',
		'notations',
		'identityConstraints',
		'documents',
		'version'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'instance creation' }
XSSchema class >> fromFile: aFileReference [
	"Read the schema in a file, with the files that it includes and imports. The rules of version 1.0 hold. Nothing comes from the network."

	^ self fromFile: aFileReference version: '1.0'
]

{ #category : 'instance creation' }
XSSchema class >> fromFile: aFileReference version: aString [
	"Read the schema in a file with the rules of a version of the standard, '1.0' or '1.1'."

	^ XSSchemaLoader new
		  version: (XSVersion named: aString);
		  locator: XSFileLocator new;
		  loadFile: aFileReference;
		  schema
]

{ #category : 'instance creation' }
XSSchema class >> fromString: aString [
	"Read the schema in a string. The rules of version 1.0 hold. What it includes or imports is not found. Take an XSSchemaLoader with a locator for this."

	^ self fromString: aString version: '1.0'
]

{ #category : 'instance creation' }
XSSchema class >> fromString: aString version: anotherString [
	"Read the schema in a string with the rules of a version of the standard, '1.0' or '1.1'."

	^ XSSchemaLoader new
		  version: (XSVersion named: anotherString);
		  load: aString at: nil;
		  schema
]

{ #category : 'adding' }
XSSchema >> at: aKind add: aComponent [
	"Add a component. aKind is the name of the element that defines it, or type for both kinds of types."

	| known |
	known := {
		         ('type' -> types).
		         ('element' -> elements).
		         ('attribute' -> attributes).
		         ('group' -> groups).
		         ('attributeGroup' -> attributeGroups).
		         ('notation' -> notations).
		         ('identityConstraint' -> identityConstraints) } asDictionary at: aKind.
	known at: aComponent name put: aComponent
]

{ #category : 'accessing' }
XSSchema >> attributeGroups [

	^ attributeGroups
]

{ #category : 'accessing' }
XSSchema >> attributeNamed: aStringOrName [
	"Answer the global attribute declaration with this name, or nil."

	| name |
	name := XSName from: aStringOrName.
	^ attributes at: name ifAbsent: [ version builtInAttributes named: name ]
]

{ #category : 'accessing' }
XSSchema >> attributes [

	^ attributes
]

{ #category : 'accessing' }
XSSchema >> documents [

	^ documents
]

{ #category : 'accessing' }
XSSchema >> documents: anObject [

	documents := anObject
]

{ #category : 'accessing' }
XSSchema >> elementNamed: aStringOrName [
	"Answer the global element declaration with this name, or nil."

	^ elements at: (XSName from: aStringOrName) ifAbsent: [ nil ]
]

{ #category : 'accessing' }
XSSchema >> elements [

	^ elements
]

{ #category : 'accessing' }
XSSchema >> groups [

	^ groups
]

{ #category : 'accessing' }
XSSchema >> identityConstraints [

	^ identityConstraints
]

{ #category : 'initialization' }
XSSchema >> initialize [

	super initialize.
	version := XSVersion default.
	types := Dictionary new.
	elements := Dictionary new.
	attributes := Dictionary new.
	groups := Dictionary new.
	attributeGroups := Dictionary new.
	notations := Dictionary new.
	identityConstraints := Dictionary new.
	documents := #(  )
]

{ #category : 'accessing' }
XSSchema >> namespaces [
	"Answer the target namespaces of my documents."

	^ documents collect: [ :each | each targetNamespace ] as: Set
]

{ #category : 'accessing' }
XSSchema >> notations [

	^ notations
]

{ #category : 'printing' }
XSSchema >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: '(elements: ';
		print: elements size;
		nextPutAll: ', types: ';
		print: types size;
		nextPut: $)
]

{ #category : 'accessing' }
XSSchema >> typeNamed: aStringOrName [
	"Answer the type with this name, or nil. The types of the standard have names as well, such as {http://www.w3.org/2001/XMLSchema}string."

	| name |
	name := XSName from: aStringOrName.
	^ types at: name ifAbsent: [ version builtInTypes typeNamed: name ]
]

{ #category : 'accessing' }
XSSchema >> types [

	^ types
]

{ #category : 'validating' }
XSSchema >> validate: aSource [
	"Validate the document in a string, in bytes or in a stream. Answer an XSReport with all errors."

	^ (XSValidator on: self) validate: aSource
]

{ #category : 'validating' }
XSSchema >> validateFile: aFileReference [
	"Validate the document in a file while it is read, so that it can be large. Answer an XSReport with all errors."

	^ (XSValidator on: self) validateFile: aFileReference
]

{ #category : 'validating' }
XSSchema >> validateTree: aNode [
	"Validate a document or an element of XMLParser. The answer, an XSTreeReport, also has the types and the values of its elements."

	^ (XSValidator on: self) validateTree: aNode
]

{ #category : 'accessing' }
XSSchema >> version [
	"The version of the standard whose rules hold for me and for my validators, see XSVersion."

	^ version
]

{ #category : 'accessing' }
XSSchema >> version: anXSVersion [

	version := anXSVersion
]
