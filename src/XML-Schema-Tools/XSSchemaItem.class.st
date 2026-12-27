"
I am a line in the tree that shows a schema in the inspector: an element, an attribute, a type, a wildcard or a group of a content model.

My children are made when the tree asks for them. So a type that contains itself is no problem.

	(XSSchemaItem forType: (schema typeNamed: '{urn:shop}order')) children
"
Class {
	#name : 'XSSchemaItem',
	#superclass : 'Object',
	#instVars : [
		'name',
		'kind',
		'occurs',
		'type',
		'component'
	],
	#category : 'XML-Schema-Tools',
	#package : 'XML-Schema-Tools'
}

{ #category : 'instance creation' }
XSSchemaItem class >> forAlternative: aTypeAlternative [

	^ self new
		  setName: nil
		  kind: 'alternative'
		  type: aTypeAlternative type
		  component: aTypeAlternative
]

{ #category : 'instance creation' }
XSSchemaItem class >> forAssertion: anAssertion [

	^ self new
		  setName: nil
		  kind: 'assertion'
		  type: nil
		  component: anAssertion
]

{ #category : 'instance creation' }
XSSchemaItem class >> forAttribute: aDeclaration [

	^ self new setName: aDeclaration name kind: 'attribute' type: aDeclaration type component: aDeclaration
]

{ #category : 'instance creation' }
XSSchemaItem class >> forAttributeUse: anAttributeUse [

	^ self new
		  setName: anAttributeUse name
			  kind: 'attribute'
			  type: anAttributeUse type
			  component: anAttributeUse;
		  occurs: (anAttributeUse isRequired
				   ifTrue: [ '1' ]
				   ifFalse: [ '0..1' ])
]

{ #category : 'instance creation' }
XSSchemaItem class >> forAttributeWildcard: aWildcard [

	^ self new setName: nil kind: 'any attribute' type: nil component: aWildcard
]

{ #category : 'instance creation' }
XSSchemaItem class >> forElement: aDeclaration [

	^ self new setName: aDeclaration name kind: 'element' type: aDeclaration type component: aDeclaration
]

{ #category : 'instance creation' }
XSSchemaItem class >> forOpenContent: anOpenContent [

	^ self new
		  setName: nil
		  kind: 'open content'
		  type: nil
		  component: anOpenContent
]

{ #category : 'instance creation' }
XSSchemaItem class >> forParticle: aParticle [

	| term isElement |
	term := aParticle term.
	isElement := aParticle kind = 'element'.
	^ self new
		  setName: (isElement ifTrue: [ term name ])
			  kind: aParticle kind
			  type: (isElement ifTrue: [ term type ])
			  component: term;
		  occurs: (self rangeOf: aParticle)
]

{ #category : 'instance creation' }
XSSchemaItem class >> forType: aType [

	^ self new
		  setName: aType name
		  kind: (aType isComplexType
				   ifTrue: [ 'complex type' ]
				   ifFalse: [ aType variety asString , ' type' ])
		  type: aType baseType
		  component: aType
]

{ #category : 'private' }
XSSchemaItem class >> rangeOf: aParticle [

	| max |
	max := aParticle max ifNil: [ '*' ] ifNotNil: [ :limit | limit printString ].
	^ aParticle min printString = max
		  ifTrue: [ max ]
		  ifFalse: [ String streamContents: [ :stream | stream << aParticle min printString << '..' << max ] ]
]

{ #category : 'instance creation' }
XSSchemaItem class >> sorted: aDictionary by: aBlock [
	"Answer the items for the components of a schema, sorted by their names."

	^ (aDictionary values collect: aBlock) sorted: #nameLabel ascending
]

{ #category : 'presenting' }
XSSchemaItem class >> tableFor: aCollection in: aBuilder [
	"Answer a tree for the inspector that shows these items."

	^ aBuilder newTreeTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Name' evaluated: [ :each | each nameLabel ]);
		  addColumn: (SpStringTableColumn title: 'Kind' evaluated: [ :each | each kind ]);
		  addColumn: (SpStringTableColumn title: 'Occurs' evaluated: [ :each | each occurs ]);
		  addColumn: (SpStringTableColumn title: 'Type' evaluated: [ :each | each typeLabel ]);
		  addColumn: (SpStringTableColumn title: 'Values' evaluated: [ :each | each valueLabel ]);
		  roots: aCollection;
		  children: [ :each | each children ];
		  yourself
]

{ #category : 'accessing' }
XSSchemaItem >> children [

	^ component inspectorItems
]

{ #category : 'accessing' }
XSSchemaItem >> component [

	^ component
]

{ #category : 'initialization' }
XSSchemaItem >> initialize [

	super initialize.
	occurs := ''
]

{ #category : 'accessing' }
XSSchemaItem >> kind [

	^ kind
]

{ #category : 'accessing' }
XSSchemaItem >> nameLabel [

	^ name ifNil: [ '' ] ifNotNil: [ name localName ]
]

{ #category : 'accessing' }
XSSchemaItem >> occurs [
	"How often I can stand at my place, or an empty string for a global component."

	^ occurs
]

{ #category : 'accessing' }
XSSchemaItem >> occurs: aString [

	occurs := aString
]

{ #category : 'printing' }
XSSchemaItem >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << kind << ' ' << self nameLabel << ')'
]

{ #category : 'initialization' }
XSSchemaItem >> setName: anXSName kind: aString type: aType component: aComponent [

	name := anXSName.
	kind := aString.
	type := aType.
	component := aComponent
]

{ #category : 'accessing' }
XSSchemaItem >> typeLabel [
	"The name of my type. For a type it is the one that I am made from."

	type ifNil: [ ^ '' ].
	^ type name ifNil: [ 'anonymous' ] ifNotNil: [ :typeName | typeName localName ]
]

{ #category : 'accessing' }
XSSchemaItem >> valueLabel [
	"The facets of a simple type, the default or fixed value of a declaration, or the namespaces of a wildcard."

	^ component inspectorValueLabel
]
