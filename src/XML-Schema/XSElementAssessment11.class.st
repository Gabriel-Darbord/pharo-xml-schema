"
I check an element with the rules of version 1.1. I choose my type by my attributes when my declaration has type alternatives, and I evaluate the assertions of my type when I end.

An assertion that looks into me needs my content. Then I keep a small tree of it, see XSDataElement, and so do the elements in me. The tree goes away when the outermost element with such an assertion ends. An assertion that asks for attributes or for $value only needs no tree.

| schema |
schema := XSSchema fromString: '<xs:schema xmlns:xs=""http://www.w3.org/2001/XMLSchema""><xs:element name=""r""><xs:complexType><xs:attribute name=""a"" type=""xs:int""/><xs:attribute name=""b"" type=""xs:int""/><xs:assert test=""@a le @b""/></xs:complexType></xs:element></xs:schema>' version: '1.1'.
schema validate: '<r a=""2"" b=""1""/>'
"
Class {
	#name : 'XSElementAssessment11',
	#superclass : 'XSElementAssessment',
	#instVars : [
		'alternative',
		'isWild',
		'isRetaining',
		'node',
		'words'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'types' }
XSElementAssessment11 >> addInheritableTo: aDictionary [
	"Add the attributes that the elements in me inherit. Those that are there already come from a nearer element."

	attributes do: [ :each | (self isInheritable: each) ifTrue: [ aDictionary at: each name ifAbsentPut: [ each lexical ] ] ].
	parent ifNotNil: [ parent addInheritableTo: aDictionary ]
]

{ #category : 'assertions' }
XSElementAssessment11 >> addTextNode: aString [

	(validator retention addText: aString) ifNotNil: [ :order |
			| kept |
			kept := XSDataText new
				        string: aString;
				        order: order;
				        yourself.
			self hasOpenString ifTrue: [ kept openRule: openRule ].
			node addChild: kept ]
]

{ #category : 'attributes' }
XSElementAssessment11 >> addUndeclaredAttribute: anXSName value: aString for: aWildcard [
	"A type above mine can still know the type of the attribute."

	aWildcard isSkip ifFalse: [
			(type locallyDeclaredTypeOfAttribute: anXSName) ifNotNil: [ :local |
					^ self addAttribute: anXSName value: aString declaration: (XSAttributeDeclaration new
							   name: anXSName;
							   type: local;
							   yourself) ] ].
	^ super addUndeclaredAttribute: anXSName value: aString for: aWildcard
]

{ #category : 'accessing' }
XSElementAssessment11 >> alternative [

	^ alternative
]

{ #category : 'assertions' }
XSElementAssessment11 >> attributePairs [
	"What was found out about my attributes, as the tree for assertions needs it."

	^ attributes collect: [ :each |
			  | pair |
			  pair := XSDataAttribute name: each name string: (self stringOf: each type: each type) value: each value.
			  pair type: each type.
			  each openRule ifNotNil: [ :rule |
					  pair openRule: rule.
					  each type isUnion ifTrue: [ pair hideString ] ].
			  pair ]
]

{ #category : 'starting' }
XSElementAssessment11 >> beStrict: aBoolean [
	"A wildcard let me in."

	isWild := true.
	super beStrict: aBoolean
]

{ #category : 'assertions' }
XSElementAssessment11 >> checkAssertions [
	"Evaluate the assertions of my type. An element whose value is wrong has a problem already, and there is nothing to ask of it."

	| all given |
	all := type allAssertions.
	all ifEmpty: [ ^ self ].
	(self hasSimpleContent and: [ value isNil and: [ isNilled not ] ]) ifTrue: [ ^ self ].
	given := self hasSimpleContent & isNilled not ifTrue: [ value ].
	all do: [ :each |
			(each needsContent and: [ validator retention isFull ])
				ifTrue: [
						self
							problem: XSProblem limitRule
							reason:
								('{1} could not be evaluated: the element has more content than the {2} nodes and characters that are kept for assertions'
									 format: {
											 each label.
											 validator retention limit }) ]
				ifFalse: [
						each
							check: (node ifNil: [ self newNode: self attributePairs ])
							value: given
							ifFailed: [ :rule :reason | self problem: (rule ifNil: [ 'cvc-assertion' ]) reason: reason ] ] ]
]

{ #category : 'attributes' }
XSElementAssessment11 >> checkWildAttribute: anXSName value: aString for: aDeclaration [

	| local |
	super checkWildAttribute: anXSName value: aString for: aDeclaration.
	local := type locallyDeclaredTypeOfAttribute: anXSName.
	(local isNil or: [ aDeclaration type isSubstitutableFor: local excluding: #(  ) ]) ifFalse: [
			self
				problem: 'cvc-complex-type.5'
				reason: ('A type above declares this attribute with {1}, and {2} cannot stand for it' format: {
							 local label.
							 aDeclaration type label })
				attribute: anXSName ]
]

{ #category : 'attributes' }
XSElementAssessment11 >> checkWildIdentifier: anXSName [
	"In this version an element can have several IDs."

	
]

{ #category : 'ending' }
XSElementAssessment11 >> end [

	super end.
	isRetaining ifTrue: [ self endNode ].
	isSkipped ifFalse: [ self checkAssertions ].
	(isRetaining and: [ parent isNotNil and: [ parent isRetaining ] ]) ifFalse: [ ^ isRetaining ifTrue: [ validator retention end ] ].
	(node isNil or: [ parent node isNil ]) ifTrue: [ ^ self ].
	isSkipped ifFalse: [ self giveTypeToNode ].
	parent node addChild: node
]

{ #category : 'content' }
XSElementAssessment11 >> endNode [
	"All that is in me is known now, but not yet for my own assertions: they see me without a type."

	node ifNil: [ ^ self ].
	self keepWords.
	isSkipped ifTrue: [ ^ openRule ifNotNil: [ self endUncheckedNode ] ].
	node openRule: openRule.
	isNilled ifTrue: [ ^ node beNilled ].
	self hasSimpleContent ifTrue: [ ^ self keepText: (self stringOf: self type: type simpleContent) ].
	(isDefault and: [ lexical isNotNil ]) ifTrue: [ self keepText: lexical ]
]

{ #category : 'content' }
XSElementAssessment11 >> endUncheckedNode [
	"Nobody knows my type. When I am empty, I can still have a default value, so there is a text that nobody knows."

	node beUncheckedFor: openRule.
	node children ifEmpty: [ self addTextNode: '' ]
]

{ #category : 'types' }
XSElementAssessment11 >> findType: anArray [

	| local |
	super findType: anArray.
	isSkipped ifTrue: [ ^ self ].
	type isErrorType ifTrue: [ ^ self refuseErrorType ].
	isWild ifFalse: [ ^ self ].
	local := parent type locallyDeclaredTypeOf: name.
	(local isNil or: [ type isSubstitutableFor: local excluding: #(  ) ]) ifFalse: [
			self
				problem: 'cvc-complex-type.5'
				reason: ('The type around the element {1} declares this name with {2}, and {3} cannot stand for it' format: {
							 name localName.
							 local label.
							 type label }) ]
]

{ #category : 'content' }
XSElementAssessment11 >> giveTypeToNode [
	"The assertions of the elements around me see me with my type and my value."

	node type: type.
	self hasSimpleContent ifTrue: [ ^ value ifNil: [ node content: 'simple' ] ifNotNil: [ node value: value ] ].
	node content: (type particle ifNil: [ 'empty' ] ifNotNil: [
				 type isMixed
					 ifTrue: [ 'mixed' ]
					 ifFalse: [ 'element-only' ] ])
]

{ #category : 'assertions' }
XSElementAssessment11 >> hasOpenString [
	"Answer whether nobody knows what becomes of the white space in me."

	^ openRule isNotNil and: [ isSkipped or: [ type simpleContent isUnion ] ]
]

{ #category : 'content' }
XSElementAssessment11 >> identifyContent [
	"An ID in my content names the element around me. Without one it names nothing."

	parent ifNotNil: [ ^ super identifyContent ].
	value atomsDo: [ :atom |
			atom type identityKind = 'ID' ifTrue: [
				^ self problem: 'cvc-id.1' reason: ('The ID ''{1}'' in the content of the root names no element' format: { atom value }) ] ].
	super identifyContent
]

{ #category : 'initialization' }
XSElementAssessment11 >> initialize [

	super initialize.
	isWild := false.
	isRetaining := false
]

{ #category : 'types' }
XSElementAssessment11 >> isInheritable: anAttribute [
	"The use in my type counts, or else the declaration."

	^ type attributeUses
		  at: anAttribute name
		  ifPresent: [ :use | use isInheritable ]
		  ifAbsent: [ anAttribute declaration isNotNil and: [ anAttribute declaration isInheritable ] ]
]

{ #category : 'accessing' }
XSElementAssessment11 >> isRetaining [

	^ isRetaining
]

{ #category : 'assertions' }
XSElementAssessment11 >> keepText: aString [

	aString ifNotEmpty: [ self addTextNode: aString ]
]

{ #category : 'assertions' }
XSElementAssessment11 >> keepWords [
	"The text up to here is one node. Spaces between the elements of a content without text are none."

	| string |
	words ifNil: [ ^ self ].
	string := words contents.
	words := nil.
	(isSkipped or: [ type isMixed ]) ifTrue: [ self keepText: string ]
]

{ #category : 'assertions' }
XSElementAssessment11 >> newNode: aCollection [
	"Answer an element for the tree, with these attributes. Its type comes later: an assertion does not see the type of its own element."

	| result |
	result := XSDataElement new
		          name: name;
		          context: context;
		          order: 0;
		          yourself.
	aCollection withIndexDo: [ :each :index | each order: index ].
	^ result
		  attributes: aCollection asArray;
		  yourself
]

{ #category : 'accessing' }
XSElementAssessment11 >> node [
	"The tree that assertions see, or nil when no assertion needs it."

	^ node
]

{ #category : 'types' }
XSElementAssessment11 >> nodeForAlternatives: anArray [
	"The conditions see my attributes as they are written, and those that I inherit."

	| all |
	all := OrderedDictionary new.
	anArray do: [ :each | all at: each key put: each value ].
	parent ifNotNil: [ parent addInheritableTo: all ].
	^ XSDataElement new
		  name: name;
		  context: context;
		  content: 'empty';
		  attributes: (all associations collect: [ :each | XSDataAttribute name: each key string: each value value: nil ]);
		  yourself
]

{ #category : 'types' }
XSElementAssessment11 >> refuseErrorType [

	self problem: 'cvc-type.3.1.3' reason: (alternative ifNil: [ 'No element can have the type error' ] ifNotNil: [
				 alternative condition
					 ifNil: [ 'The element satisfies no condition of the type alternatives, and then its type is error' ]
					 ifNotNil: [ :condition |
					 'The condition {1} is true, and then the type of the element is error' format: { condition source printString } ] ]).
	self beSkippedForError
]

{ #category : 'types' }
XSElementAssessment11 >> selectType: anArray [
	"The type alternatives choose before anything else is known about me. A lax wildcard gives me the type that the type around me has for my name. When no type can be chosen, nothing in me can be checked."

	declaration ifNil: [ ^ isWild & isStrict not ifTrue: [ parent type locallyDeclaredTypeOf: name ] ].
	declaration typeTable ifNil: [ ^ declaration type ].
	alternative := [ declaration typeTable alternativeFor: (self nodeForAlternatives: anArray) ]
		               on: XSLimitReached
		               do: [ :error |
				               self problem: error openRule reason: 'The type of the element could not be chosen. ' , error sentence.
				               self noteRule: error openRule for: self.
				               self beSkippedForError.
				               ^ self version builtInTypes anyType ].
	^ alternative type
]

{ #category : 'starting' }
XSElementAssessment11 >> skippedPairs: anArray [
	"My attributes, which were not checked."

	^ anArray collect: [ :each |
			  | pair |
			  pair := XSDataAttribute name: each key string: each value value: nil.
			  openRule ifNotNil: [ pair beUncheckedFor: openRule ].
			  pair ]
]

{ #category : 'starting' }
XSElementAssessment11 >> start: anArray [

	super start: anArray.
	isRetaining := (parent isNotNil and: [ parent isRetaining ]) or: [ isSkipped not and: [ type needsRetainedContent ] ].
	isRetaining ifTrue: [ self startNode: anArray ]
]

{ #category : 'starting' }
XSElementAssessment11 >> startChild: anAssessment [
	"When nobody knows my type, nobody knows those of my children."

	self keepWords.
	isSkipped ifTrue: [ anAssessment openRule: openRule ].
	^ super startChild: anAssessment
]

{ #category : 'starting' }
XSElementAssessment11 >> startNode: anArray [
	"Keep me for an assertion, as long as there is room for me and all my attributes. An assertion that needs no content gets a node of its own."

	| pairs found |
	pairs := isSkipped
		         ifTrue: [ self skippedPairs: anArray ]
		         ifFalse: [ self attributePairs ].
	validator retention addNode ifNil: [ ^ self ].
	found := self newNode: pairs.
	found order: validator retention lastOrder.
	pairs do: [ :each | each order: ((validator retention addTextOfSize: each stringSize) ifNil: [ ^ self ]) ].
	node := found
]

{ #category : 'assertions' }
XSElementAssessment11 >> stringOf: anAssessment type: aSimpleType [
	"The string that an assertion sees, after the type handled the white space. For an open value of a union nobody knows which member does this."

	anAssessment value ifNotNil: [ :found | ^ found lexical ].
	(anAssessment openRule isNil or: [ aSimpleType isUnion ]) ifTrue: [ ^ anAssessment lexical ifNil: [ '' ] ].
	^ aSimpleType normalize: anAssessment lexical
]

{ #category : 'content' }
XSElementAssessment11 >> text: aString [

	super text: aString.
	node ifNil: [ ^ self ].
	(isSkipped or: [ self hasSimpleContent not ]) ifTrue: [
			words ifNil: [ words := WriteStream on: String new ].
			words nextPutAll: aString ]
]
