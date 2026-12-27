"
I am a complex type in version 1.1. Besides my content model I can have an open content, see XSOpenContent, and assertions.

	(schema typeNamed: 'order') assertions.
"
Class {
	#name : 'XSComplexType11',
	#superclass : 'XSComplexType',
	#instVars : [
		'openContent',
		'assertions',
		'ownParticle',
		'elementTypes',
		'allAssertions',
		'needsRetainedContent'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSComplexType11 >> allAssertions [
	"The assertions that an element with my type has to satisfy, those of my base type first."

	^ allAssertions ifNil: [
			  allAssertions := (baseType isNil or: [ baseType isSimpleType or: [ baseType == self ] ])
				                   ifTrue: [ self assertions ]
				                   ifFalse: [ baseType allAssertions , self assertions ] ]
]

{ #category : 'accessing' }
XSComplexType11 >> assertions [
	"The assertions of my own step of derivation."

	^ assertions ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
XSComplexType11 >> assertions: anArray [

	assertions := anArray.
	anArray do: [ :each | each type: self ]
]

{ #category : 'accessing' }
XSComplexType11 >> contentModel [

	^ contentModel ifNil: [ contentModel := XSContentModel11 for: particle open: openContent ]
]

{ #category : 'accessing' }
XSComplexType11 >> contentModel: aContentModel [

	contentModel := aContentModel
]

{ #category : 'accessing' }
XSComplexType11 >> elementTypes [
	"The types of the elements in my content by their names, with those of the substitution groups."

	^ elementTypes ifNil: [
			  | result |
			  result := Dictionary new.
			  (particle isNotNil and: [ self isAnyType not ]) ifTrue: [
					  particle leavesDo: [ :leaf |
						  leaf kind = 'element' ifTrue: [ leaf term declarations do: [ :each | result at: each name put: each type ] ] ] ].
			  elementTypes := result ]
]

{ #category : 'accessing' }
XSComplexType11 >> locallyDeclaredTypeOf: anXSName [

	self isAnyType ifTrue: [ ^ nil ].
	^ self elementTypes at: anXSName ifAbsent: [ baseType locallyDeclaredTypeOf: anXSName ]
]

{ #category : 'accessing' }
XSComplexType11 >> locallyDeclaredTypeOfAttribute: anXSName [

	self isAnyType ifTrue: [ ^ nil ].
	^ attributeUses at: anXSName ifPresent: [ :use | use type ] ifAbsent: [ baseType locallyDeclaredTypeOfAttribute: anXSName ]
]

{ #category : 'testing' }
XSComplexType11 >> needsRetainedContent [
	"Answer whether one of my assertions looks into the element."

	^ needsRetainedContent ifNil: [ needsRetainedContent := self allAssertions anySatisfy: [ :each | each needsContent ] ]
]

{ #category : 'accessing' }
XSComplexType11 >> openContent [

	^ openContent
]

{ #category : 'accessing' }
XSComplexType11 >> openContent: anOpenContent [

	openContent := anOpenContent
]

{ #category : 'accessing' }
XSComplexType11 >> ownParticle [
	"The particle that I add to that of my base type when I extend it, or nil."

	^ ownParticle
]

{ #category : 'accessing' }
XSComplexType11 >> ownParticle: aParticle [

	ownParticle := aParticle
]
