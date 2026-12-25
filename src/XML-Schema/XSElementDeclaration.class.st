"
I declare an element.

My substitutes are the declarations of my substitution group by their names, without myself. Each of them may stand where I am expected. The builder of the schema fills them in.
"
Class {
	#name : 'XSElementDeclaration',
	#superclass : 'XSDeclaration',
	#instVars : [
		'isNillable',
		'isAbstract',
		'block',
		'final',
		'head',
		'substitutes',
		'identityConstraints'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'testing' }
XSElementDeclaration >> allows: anXSName [
	"Answer whether an element with this name may stand where I am expected."

	^ (self declarationFor: anXSName) isNotNil
]

{ #category : 'accessing' }
XSElementDeclaration >> block [

	^ block
]

{ #category : 'accessing' }
XSElementDeclaration >> block: anObject [

	block := anObject
]

{ #category : 'accessing' }
XSElementDeclaration >> declarationFor: anXSName [
	"Answer myself or the member of my substitution group with this name, or nil."

	^ name = anXSName
		  ifTrue: [ self ]
		  ifFalse: [ substitutes at: anXSName ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
XSElementDeclaration >> declarations [
	"Myself and the members of my substitution group."

	^ substitutes isEmpty
		  ifTrue: [ { self } ]
		  ifFalse: [ { self } , substitutes values ]
]

{ #category : 'validating' }
XSElementDeclaration >> declare: anAssessment [
	"An element of a document stands where I am. It belongs to me or to a member of my substitution group."

	anAssessment declaration: (self declarationFor: anAssessment name)
]

{ #category : 'accessing' }
XSElementDeclaration >> final [

	^ final
]

{ #category : 'accessing' }
XSElementDeclaration >> final: anObject [

	final := anObject
]

{ #category : 'accessing' }
XSElementDeclaration >> head [

	^ head
]

{ #category : 'accessing' }
XSElementDeclaration >> head: anObject [

	head := anObject
]

{ #category : 'accessing' }
XSElementDeclaration >> identityConstraints [

	^ identityConstraints
]

{ #category : 'accessing' }
XSElementDeclaration >> identityConstraints: anObject [

	identityConstraints := anObject
]

{ #category : 'initialization' }
XSElementDeclaration >> initialize [

	super initialize.
	isNillable := false.
	isAbstract := false.
	block := #(  ).
	final := #(  ).
	substitutes := Dictionary new.
	identityConstraints := #(  )
]

{ #category : 'accessing' }
XSElementDeclaration >> isAbstract [

	^ isAbstract
]

{ #category : 'accessing' }
XSElementDeclaration >> isAbstract: anObject [

	isAbstract := anObject
]

{ #category : 'testing' }
XSElementDeclaration >> isModelGroup [

	^ false
]

{ #category : 'accessing' }
XSElementDeclaration >> isNillable [

	^ isNillable
]

{ #category : 'accessing' }
XSElementDeclaration >> isNillable: anObject [

	isNillable := anObject
]

{ #category : 'testing' }
XSElementDeclaration >> isSubstitutableFor: anElement [
	"The rule cos-equiv-derived-ok-rec: answer whether I belong to the substitution group of anElement, with the ways of derivation that are blocked there."

	| next blocked |
	(anElement block includes: 'substitution') ifTrue: [ ^ false ].
	next := head.
	[ next == anElement ] whileFalse: [ next := (next ifNil: [ ^ false ]) head ].
	blocked := type blocksUpTo: anElement type.
	blocked addAll: anElement block.
	^ (type derivationsUpTo: anElement type) noneSatisfy: [ :each | blocked includes: each ]
]

{ #category : 'accessing' }
XSElementDeclaration >> kind [

	^ 'element'
]

{ #category : 'enumerating' }
XSElementDeclaration >> leavesOf: aParticle do: aBlock [

	aBlock value: aParticle
]

{ #category : 'accessing' }
XSElementDeclaration >> names [
	"My name and those of my substitution group."

	^ { name } , substitutes keys
]

{ #category : 'accessing' }
XSElementDeclaration >> substitutes [

	^ substitutes
]

{ #category : 'accessing' }
XSElementDeclaration >> substitutes: anObject [

	substitutes := anObject
]

{ #category : 'converting' }
XSElementDeclaration >> termFor: aParticle withSmallCounts: aBoolean [

	^ XSLeafTerm on: aParticle
]

{ #category : 'accessing' }
XSElementDeclaration >> totalMax [

	^ 1
]

{ #category : 'accessing' }
XSElementDeclaration >> totalMin [

	^ 1
]

{ #category : 'converting' }
XSElementDeclaration >> withoutSubstitutes [
	"Answer a copy that stands for my own name only."

	^ self copy
		  substitutes: Dictionary new;
		  yourself
]
