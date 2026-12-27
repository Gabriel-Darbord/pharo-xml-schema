"
I am what a validation found out about an element: its declaration, its type, its value and its attributes. I also do the work: I check the attributes, and the content while it comes.

I am skipped when nothing is to check in me: a wildcard says so, or an error before makes it impossible to know my declaration.
"
Class {
	#name : 'XSElementAssessment',
	#superclass : 'XSAssessment',
	#instVars : [
		'validator',
		'parent',
		'serial',
		'line',
		'column',
		'position',
		'counts',
		'context',
		'type',
		'attributes',
		'state',
		'text',
		'notes',
		'hasChildren',
		'isSkipped',
		'isStrict',
		'isRecovering',
		'keys',
		'isNilled'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'attributes' }
XSElementAssessment >> addAttribute: anXSName value: aString declaration: aDeclaration [

	| result |
	result := XSAttributeAssessment new
		          name: anXSName;
		          lexical: aString;
		          declaration: aDeclaration;
		          yourself.
	result value: (aDeclaration type typedValueFrom: aString in: context ifInvalid: [ :rule :reason |
				 self problem: rule reason: reason attribute: anXSName.
				 self noteRule: rule for: result.
				 nil ]).
	attributes add: result.
	result value ifNotNil: [ :found |
			validator
				identify: found
				owner: serial
				in: self
				attribute: anXSName ].
	^ result
]

{ #category : 'identity' }
XSElementAssessment >> addKeys: aDictionary for: aConstraint [
	"A child gives me its keys. Those that two children have count for none of them."

	| known |
	keys ifNil: [ keys := IdentityDictionary new ].
	known := keys at: aConstraint ifAbsent: [ ^ keys at: aConstraint put: (aDictionary reject: [ :each | each = 0 ]) ].
	aDictionary keysAndValuesDo: [ :sequence :number |
			number = 0 ifFalse: [
					known at: sequence put: ((known includesKey: sequence)
							 ifTrue: [ 0 ]
							 ifFalse: [ number ]) ] ]
]

{ #category : 'identity' }
XSElementAssessment >> addOwnKeys: aDictionary for: aConstraint [
	"What the constraint found in me hides what it found in my children."

	keys ifNil: [ keys := IdentityDictionary new ].
	keys at: aConstraint ifPresent: [ :known | known addAll: aDictionary ] ifAbsentPut: [ aDictionary ]
]

{ #category : 'problems' }
XSElementAssessment >> addReferenceProblem: aRule reason: aString [
	"What I refer to is not in the document. This may come from another error."

	validator addReferenceProblem: (self newProblem: aRule reason: aString)
]

{ #category : 'content' }
XSElementAssessment >> addText: aString [
	"Most elements get their text in one piece."

	text ifNil: [ ^ text := aString ].
	text isString ifTrue: [
			text := (WriteStream on: String new)
				        nextPutAll: text;
				        yourself ].
	text nextPutAll: aString
]

{ #category : 'attributes' }
XSElementAssessment >> addUndeclaredAttribute: anXSName value: aString for: aWildcard [
	"A wildcard let the attribute in, and nothing tells its type."

	attributes add: (XSAttributeAssessment new
			 name: anXSName;
			 lexical: aString;
			 yourself)
]

{ #category : 'accessing' }
XSElementAssessment >> alternative [
	"The XSTypeAlternative that gave me my type, or nil. Only version 1.1 has them."

	^ nil
]

{ #category : 'accessing' }
XSElementAssessment >> attributeNamed: aStringOrName [
	"Answer what was found out about the attribute with this name, or nil when there is none."

	| attribute |
	attribute := XSName from: aStringOrName.
	^ attributes detect: [ :each | each name = attribute ] ifNone: [ nil ]
]

{ #category : 'accessing' }
XSElementAssessment >> attributes [
	"What was found out about my attributes: those of the document, and then those that have a default value."

	^ attributes
]

{ #category : 'problems' }
XSElementAssessment >> beIncomplete [

	validator beIncomplete
]

{ #category : 'starting' }
XSElementAssessment >> beRoot [

	isStrict := true.
	declaration := validator schema elementNamed: name
]

{ #category : 'starting' }
XSElementAssessment >> beSkipped [
	"Nothing is checked in me."

	isSkipped := true
]

{ #category : 'starting' }
XSElementAssessment >> beSkippedForError [
	"I should not be here. So nobody knows how to check me, and what I contain is missing for the checks of the whole document."

	self beSkipped.
	validator beIncomplete
]

{ #category : 'starting' }
XSElementAssessment >> beStrict: aBoolean [
	"Answer to a wildcard whether I need a declaration."

	isStrict := aBoolean.
	declaration := validator schema elementNamed: name
]

{ #category : 'types' }
XSElementAssessment >> blockedDerivations [
	"The ways of derivation that my declaration forbids for xsi:type."

	^ declaration ifNil: [ #(  ) ] ifNotNil: [ declaration block ]
]

{ #category : 'attributes' }
XSElementAssessment >> checkAttribute: anXSName value: aString for: anAttributeUse [

	| constraint found |
	found := self addAttribute: anXSName value: aString declaration: anAttributeUse declaration.
	constraint := anAttributeUse constraint ifNil: [ ^ self ].
	(constraint isFixed and: [ found value isNotNil and: [ found value ~= constraint value ] ]) ifFalse: [ ^ self ].
	self
		problem: (anAttributeUse ownConstraint ifNil: [ 'cvc-attribute.4' ] ifNotNil: [ 'cvc-au' ])
		reason: ('The value has to be ''{1}''' format: { constraint lexical })
		attribute: anXSName
]

{ #category : 'attributes' }
XSElementAssessment >> checkAttributes: anArray [

	| uses |
	uses := type attributeUses.
	anArray ifNotEmpty: [ attributes := OrderedCollection new: anArray size ].
	anArray do: [ :each |
			(uses at: each key ifAbsent: [ nil ])
				ifNil: [ self checkOtherAttribute: each key value: each value ]
				ifNotNil: [ :use | self checkAttribute: each key value: each value for: use ] ].
	uses ifNotEmpty: [ self completeAttributes: uses ]
]

{ #category : 'content' }
XSElementAssessment >> checkContent [

	(state isNil or: [ state isComplete or: [ isRecovering ] ]) ifFalse: [
			self problem: 'cvc-complex-type.2.4' reason: ('The element {1} ends too early. {2}' format: {
						 name localName.
						 self expectation }) ].
	isNilled ifTrue: [ ^ self ].
	text := text ifNotNil: [
			        text isString
				        ifTrue: [ text ]
				        ifFalse: [ text contents ] ].
	self constraint ifNotNil: [ :constraint |
			text isNil & hasChildren not ifTrue: [ ^ self takeDefault: constraint ].
			constraint isFixed ifTrue: [ ^ self checkFixed: constraint ] ].
	self hasSimpleContent & hasChildren not ifTrue: [ self takeText: (text ifNil: [ '' ]) ]
]

{ #category : 'content' }
XSElementAssessment >> checkFixed: aConstraint [

	| fixed |
	hasChildren ifTrue: [
			^ self
				  problem: 'cvc-elt.5.2.2.1'
				  reason: ('The element {1} has a fixed value, so it may not contain other elements' format: { name localName }) ].
	self hasSimpleContent ifFalse: [
			lexical := text.
			^ text = aConstraint lexical ifFalse: [ self refuseValue: 'cvc-elt.5.2.2.2.1' for: aConstraint ] ].
	self takeText: text.
	value ifNil: [ ^ self ].
	fixed := self valueOf: aConstraint ifInvalid: [ :rule :reason |
			         (XSProblem isOpenRule: rule) ifTrue: [ ^ self problem: rule reason: reason ].
			         nil ].
	value = fixed ifFalse: [ self refuseValue: 'cvc-elt.5.2.2.2.2' for: aConstraint ]
]

{ #category : 'attributes' }
XSElementAssessment >> checkOtherAttribute: anXSName value: aString [
	"The type does not name this attribute."

	| wildcard found |
	(self version builtInAttributes isInstanceAttribute: anXSName) ifTrue: [
		^ self addAttribute: anXSName value: aString declaration: (self version builtInAttributes named: anXSName) ].
	type isSimpleType ifTrue: [
		^ self problem: 'cvc-type.3.1.1' reason: 'An element with a simple type has no attributes' attribute: anXSName ].
	wildcard := type attributeWildcard ifNil: [ ^ self refuseAttribute: anXSName rule: 'cvc-complex-type.3.2.1' ].
	(wildcard allows: anXSName) ifFalse: [ ^ self refuseAttribute: anXSName rule: 'cvc-complex-type.3.2.2' ].
	found := wildcard isSkip ifFalse: [ validator schema attributeNamed: anXSName ].
	found ifNotNil: [ ^ self checkWildAttribute: anXSName value: aString for: found ].
	wildcard isStrict ifTrue: [
			self
				problem: 'cvc-attribute.1'
				reason: ('The schema has no declaration for the attribute {1}' format: { anXSName })
				attribute: anXSName ].
	self addUndeclaredAttribute: anXSName value: aString for: wildcard
]

{ #category : 'attributes' }
XSElementAssessment >> checkWildAttribute: anXSName value: aString for: aDeclaration [
	"A wildcard lets this attribute in, and the schema declares it."

	| found |
	aDeclaration type isDerivedFromID ifTrue: [ self checkWildIdentifier: anXSName ].
	found := self addAttribute: anXSName value: aString declaration: aDeclaration.
	(aDeclaration constraint isNotNil and: [
		 aDeclaration constraint isFixed and: [ found value isNotNil and: [ found value ~= aDeclaration constraint value ] ] ]) ifTrue: [
			self
				problem: 'cvc-attribute.4'
				reason: ('The value has to be ''{1}''' format: { aDeclaration constraint lexical })
				attribute: anXSName ]
]

{ #category : 'attributes' }
XSElementAssessment >> checkWildIdentifier: anXSName [
	"An element has one ID at most."

	(type attributeUses anySatisfy: [ :each | each type isDerivedFromID ]) ifTrue: [
		^ self
			  problem: 'cvc-complex-type.5.2'
			  reason: 'The type of the element has another attribute of the type ID'
			  attribute: anXSName ].
	(attributes anySatisfy: [ :each | each declaration isNotNil and: [ each declaration type isDerivedFromID ] ]) ifTrue: [
		self problem: 'cvc-complex-type.5.1' reason: 'The element has another attribute of the type ID' attribute: anXSName ]
]

{ #category : 'accessing' }
XSElementAssessment >> column [

	^ column
]

{ #category : 'attributes' }
XSElementAssessment >> completeAttribute: anAttributeUse [

	| constraint |
	anAttributeUse isRequired ifTrue: [
		^ self problem: 'cvc-complex-type.4' reason: ('The attribute {1} is missing' format: { anAttributeUse name }) ].
	constraint := anAttributeUse constraint.
	attributes ifEmpty: [ attributes := OrderedCollection new ].
	attributes add: (XSAttributeAssessment new
			 name: anAttributeUse name;
			 lexical: constraint lexical;
			 value: constraint value;
			 declaration: anAttributeUse declaration;
			 isDefault: true;
			 yourself).
	validator
		identify: constraint value
		owner: serial
		in: self
		attribute: anAttributeUse name
]

{ #category : 'attributes' }
XSElementAssessment >> completeAttributes: aDictionary [
	"Report the required attributes that are missing, and add the default values."

	aDictionary do: [ :use |
			(use isRequired or: [ use constraint isNotNil ]) ifTrue: [
				(attributes anySatisfy: [ :each | each name = use name ]) ifFalse: [ self completeAttribute: use ] ] ]
]

{ #category : 'content' }
XSElementAssessment >> constraint [
	"My default or fixed value in the schema."

	^ declaration ifNotNil: [ declaration constraint ]
]

{ #category : 'accessing' }
XSElementAssessment >> context [
	"The namespaces that are known here."

	^ context
]

{ #category : 'initialization' }
XSElementAssessment >> context: aContext line: aLine column: aColumn [

	context := aContext.
	line := aLine.
	column := aColumn
]

{ #category : 'private' }
XSElementAssessment >> countChild: aString [
	"Answer how many of my children have this local name, with the new one."

	counts ifNil: [ counts := Dictionary new ].
	^ counts at: aString put: (counts at: aString ifAbsent: [ 0 ]) + 1
]

{ #category : 'accessing' }
XSElementAssessment >> depth [
	"The number of elements around me."

	^ parent ifNil: [ 0 ] ifNotNil: [ parent depth + 1 ]
]

{ #category : 'ending' }
XSElementAssessment >> end [

	isSkipped ifFalse: [ self checkContent ].
	state := nil.
	text := nil
]

{ #category : 'starting' }
XSElementAssessment >> expectation [
	"A sentence that says what can come next."

	| names |
	names := state expected collect: [ :each | each label ].
	names ifEmpty: [ ^ 'No other element can follow' ].
	^ String streamContents: [ :stream |
			  stream << 'Expected is '.
			  (names first: (names size min: 5)) do: [ :each | stream << each ] separatedBy: [ stream << ' or ' ].
			  names size > 5 ifTrue: [ stream << ' or one of ' << (names size - 5) printString << ' others' ] ]
]

{ #category : 'types' }
XSElementAssessment >> findType: anArray [

	| given |
	type := self selectType: anArray.
	(declaration isNotNil and: [ declaration isAbstract ]) ifTrue: [
			self
				problem: 'cvc-elt.2'
				reason: ('The element {1} is abstract. Only a member of its substitution group may stand here' format: { name localName }) ].
	given := self instanceAttribute: 'type' in: anArray.
	given ifNotNil: [ self takeType: given ].
	type ifNil: [
			(isStrict and: [ given isNil ]) ifTrue: [
				self problem: 'cvc-elt.1' reason: ('The schema has no declaration for the element {1}' format: { name }) ].
			type := self version builtInTypes anyType ].
	type isAbstract ifTrue: [
			self
				problem: 'cvc-type.2'
				reason: (String streamContents: [ :stream | stream << 'An element cannot have ' << type label << ', because it is abstract' ]) ].
	(self instanceAttribute: 'nil' in: anArray) ifNotNil: [ :string | self takeNil: string ]
]

{ #category : 'testing' }
XSElementAssessment >> hasSimpleContent [

	^ type isNotNil and: [ type simpleContent isNotNil ]
]

{ #category : 'content' }
XSElementAssessment >> identifyContent [
	"The value of an element with the type ID names the element around it."

	validator
		identify: value
		owner: (parent ifNil: [ 0 ] ifNotNil: [ parent serial ])
		in: self
		attribute: nil
]

{ #category : 'initialization' }
XSElementAssessment >> initialize [

	super initialize.
	attributes := #(  ).
	hasChildren := false.
	isNilled := false.
	isSkipped := false.
	isStrict := false.
	isRecovering := false
]

{ #category : 'types' }
XSElementAssessment >> instanceAttribute: aString in: anArray [

	| key |
	key := XSName instance: aString.
	^ (anArray detect: [ :each | each key = key ] ifNone: [ ^ nil ]) value
]

{ #category : 'testing' }
XSElementAssessment >> isNillable [

	^ declaration isNotNil and: [ declaration isNillable ]
]

{ #category : 'testing' }
XSElementAssessment >> isNilled [
	"Answer whether the document gives me no value with xsi:nil=""true""."

	^ isNilled
]

{ #category : 'accessing' }
XSElementAssessment >> isSkipped [

	^ isSkipped
]

{ #category : 'identity' }
XSElementAssessment >> keysFor: aConstraint [
	"The key sequences of aConstraint that are known in me, each one with the number of its element, or with 0 when two elements have it."

	^ keys ifNil: [ Dictionary new ] ifNotNil: [ keys at: aConstraint ifAbsent: [ Dictionary new ] ]
]

{ #category : 'accessing' }
XSElementAssessment >> line [

	^ line
]

{ #category : 'problems' }
XSElementAssessment >> newProblem: aRule reason: aString [

	^ (XSProblem rule: aRule reason: aString)
		  uri: validator uri;
		  line: line;
		  column: column;
		  path: self path;
		  yourself
]

{ #category : 'problems' }
XSElementAssessment >> newProblem: aRule reason: aString attribute: anXSName [

	| result |
	result := self newProblem: aRule reason: aString.
	anXSName ifNotNil: [ result path: (String streamContents: [ :stream | stream << result path << '/@' << anXSName localName ]) ].
	^ result
]

{ #category : 'problems' }
XSElementAssessment >> noteRule: aRule for: anAssessment [
	"I or an attribute of mine have no value because of aRule. When it leaves the value open, the assertions around me cannot use it, and a missing ID or key can be this one."

	(XSProblem isOpenRule: aRule) ifFalse: [ ^ self ].
	anAssessment openRule: aRule.
	validator beIncomplete
]

{ #category : 'accessing' }
XSElementAssessment >> parent [

	^ parent
]

{ #category : 'identity' }
XSElementAssessment >> passKeys [
	"Give my keys to the element around me, when a keyref there asks for them."

	keys ifNil: [ ^ self ].
	parent ifNotNil: [
			keys keysAndValuesDo: [ :constraint :known |
				(validator needsKeysOf: constraint) ifTrue: [ parent addKeys: known for: constraint ] ] ].
	keys := nil
]

{ #category : 'accessing' }
XSElementAssessment >> path [
	"The way from the root to me, such as /order/item[3]. The numbers count the elements with the same local name."

	^ parent ifNil: [ '/' , name localName ] ifNotNil: [
			  '{1}/{2}[{3}]' format: {
					  parent path.
					  name localName.
					  position } ]
]

{ #category : 'accessing' }
XSElementAssessment >> position [

	^ position
]

{ #category : 'problems' }
XSElementAssessment >> problem: aRule reason: aString [

	validator addProblem: (self newProblem: aRule reason: aString)
]

{ #category : 'problems' }
XSElementAssessment >> problem: aRule reason: aString attribute: anXSName [

	validator addProblem: (self newProblem: aRule reason: aString attribute: anXSName)
]

{ #category : 'starting' }
XSElementAssessment >> recoverFor: anAssessment [
	"The child is not expected here. Report it, and answer the step to go on with, or nil."

	| step |
	step := state stepOverMissingFor: anAssessment name.
	isRecovering ifFalse: [
			anAssessment problem: 'cvc-complex-type.2.4' reason: ('The element {1} is not expected here. {2}' format: {
						 anAssessment name localName.
						 self expectation }) ].
	isRecovering := step isNil.
	step ifNotNil: [ validator beIncomplete ].
	^ step
]

{ #category : 'problems' }
XSElementAssessment >> refuse: aRule reason: aString [
	"Report this only once for me."

	notes ifNil: [ notes := Set new ].
	(notes includes: aRule) ifTrue: [ ^ self ].
	notes add: aRule.
	self problem: aRule reason: aString
]

{ #category : 'attributes' }
XSElementAssessment >> refuseAttribute: anXSName rule: aString [

	self
		problem: aString
		reason: ('The element {1} may not have the attribute {2}' format: {
					 name localName.
					 anXSName })
		attribute: anXSName
]

{ #category : 'starting' }
XSElementAssessment >> refuseChild: anAssessment [
	"There may be no elements in me at all."

	isNilled ifTrue: [ ^ self refuse: 'cvc-elt.3.2.1' reason: 'An element with xsi:nil="true" has to be empty' ].
	type isSimpleType ifTrue: [
			^ self
				  refuse: 'cvc-type.3.1.2'
				  reason: ('The element {1} may not contain other elements, because it has a simple type' format: { name localName }) ].
	type simpleContent ifNotNil: [
			^ self
				  refuse: 'cvc-complex-type.2.2'
				  reason: ('The element {1} may not contain other elements, because its type has simple content' format: { name localName }) ].
	self refuse: 'cvc-complex-type.2.1' reason: ('The element {1} has to be empty' format: { name localName })
]

{ #category : 'content' }
XSElementAssessment >> refuseValue: aString for: aConstraint [

	self problem: aString reason: ('The value has to be ''{1}''' format: { aConstraint lexical })
]

{ #category : 'types' }
XSElementAssessment >> selectType: anArray [
	"Answer the type that my declaration gives me, or nil."

	^ declaration ifNotNil: [ declaration type ]
]

{ #category : 'accessing' }
XSElementAssessment >> serial [

	^ serial
]

{ #category : 'initialization' }
XSElementAssessment >> setName: anXSName parent: anAssessment validator: aValidator serial: anInteger [

	name := anXSName.
	parent := anAssessment.
	validator := aValidator.
	serial := anInteger.
	position := parent ifNil: [ 1 ] ifNotNil: [ parent countChild: anXSName localName ]
]

{ #category : 'starting' }
XSElementAssessment >> start: anArray [
	"Find my declaration and my type, and check my attributes. anArray associates the names of the attributes with their values."

	parent ifNil: [ self beRoot ] ifNotNil: [ parent startChild: self ].
	isSkipped ifTrue: [ ^ self ].
	self findType: anArray.
	isSkipped ifTrue: [ ^ self ].
	self checkAttributes: anArray.
	self startContent
]

{ #category : 'starting' }
XSElementAssessment >> startChild: anAssessment [
	"Tell a new child which declaration it has."

	| step |
	hasChildren := true.
	isSkipped ifTrue: [ ^ anAssessment beSkipped ].
	state ifNil: [
			self refuseChild: anAssessment.
			^ anAssessment beSkippedForError ].
	step := state stepFor: anAssessment name.
	step ifNil: [ step := self recoverFor: anAssessment ] ifNotNil: [ isRecovering := false ].
	step ifNil: [ ^ anAssessment beSkippedForError ].
	state := step state.
	step particle term declare: anAssessment
]

{ #category : 'content' }
XSElementAssessment >> startContent [
	"Only content with elements has an automaton."

	(isNilled or: [ type simpleContent isNotNil or: [ type particle isNil ] ]) ifFalse: [ state := type contentModel start ]
]

{ #category : 'content' }
XSElementAssessment >> takeDefault: aConstraint [
	"I am empty, so the value of the schema counts."

	isDefault := true.
	lexical := aConstraint lexical.
	self hasSimpleContent ifFalse: [
			^ type isMixed ifFalse: [
					  self problem: 'cvc-elt.5.1.1' reason: ('The default value ''{1}'' is not allowed for {2}' format: {
								   lexical.
								   type label }) ] ].
	value := self valueOf: aConstraint ifInvalid: [ :rule :reason |
			         self noteRule: rule for: self.
			         ^ self
				           problem: (XSProblem rule: rule standingFor: 'cvc-elt.5.1.1')
				           reason:
				           (openRule ifNil: [ 'The default value does not belong to the type of the element. ' , reason ] ifNotNil: [ reason ]) ].
	self identifyContent
]

{ #category : 'types' }
XSElementAssessment >> takeNil: aString [

	| wanted |
	declaration ifNil: [ ^ self ].
	declaration isNillable ifFalse: [
		^ self problem: 'cvc-elt.3.1' reason: ('The element {1} is not nillable, so it cannot have xsi:nil' format: { name localName }) ].
	wanted := self version builtInTypes boolean typedValueFrom: aString in: context ifInvalid: [ :rule :reason | ^ self ].
	wanted value ifFalse: [ ^ self ].
	isNilled := true.
	(declaration constraint isNotNil and: [ declaration constraint isFixed ]) ifTrue: [
		self problem: 'cvc-elt.3.2.2' reason: 'An element with a fixed value cannot have xsi:nil="true"' ]
]

{ #category : 'content' }
XSElementAssessment >> takeText: aString [

	lexical := aString.
	value := type simpleContent typedValueFrom: aString in: context ifInvalid: [ :rule :reason |
			         self problem: rule reason: reason.
			         self noteRule: rule for: self.
			         ^ self ].
	self identifyContent
]

{ #category : 'types' }
XSElementAssessment >> takeType: aString [
	"The attribute xsi:type gives me another type, which has to be derived from the declared one. When its value is no name at all, the check of the attribute tells it."

	| known found |
	known := ((self version builtInTypes named: 'QName') typedValueFrom: aString in: context ifInvalid: [ :rule :reason | ^ self ])
		         value.
	found := (validator schema typeNamed: known) ifNil: [
		         ^ self problem: 'cvc-elt.4.2' reason: ('The schema has no type {1}' format: { known }) ].
	(type isNil or: [ found isDerivedFrom: type excluding: self blockedDerivations , type block ]) ifFalse: [
			^ self problem: 'cvc-elt.4.3' reason: ('The type {1} may not replace {2} here' format: {
						   known localName.
						   type label }) ].
	type := found
]

{ #category : 'content' }
XSElementAssessment >> text: aString [
	"The parser found aString in me."

	(isSkipped or: [ aString isEmpty ]) ifTrue: [ ^ self ].
	isNilled ifTrue: [ ^ self refuse: 'cvc-elt.3.2.1' reason: 'An element with xsi:nil="true" has to be empty' ].
	type simpleContent ifNotNil: [ ^ self addText: aString ].
	state ifNil: [
		^ self
			  refuse: 'cvc-complex-type.2.1'
			  reason: ('The element {1} has to be empty, also without spaces' format: { name localName }) ].
	type isMixed ifTrue: [ ^ self constraint ifNotNil: [ self addText: aString ] ].
	(aString allSatisfy: [ :each | each isSeparator ]) ifFalse: [
		self refuse: 'cvc-complex-type.2.3' reason: ('There may be no text between the elements in {1}' format: { name localName }) ]
]

{ #category : 'accessing' }
XSElementAssessment >> type [

	^ type
]

{ #category : 'content' }
XSElementAssessment >> valueOf: aConstraint ifInvalid: aBlock [
	"The attribute xsi:type may have given me another type than the one that the value was read with."

	^ (type == declaration type and: [ aConstraint value isNotNil ])
		  ifTrue: [ aConstraint value ]
		  ifFalse: [ type simpleContent typedValueFrom: aConstraint lexical in: context ifInvalid: aBlock ]
]

{ #category : 'accessing' }
XSElementAssessment >> valueOfAttribute: aStringOrName [
	"Answer the value of an attribute as an object of Pharo, or nil."

	^ (self attributeNamed: aStringOrName) ifNotNil: [ :attribute | attribute asObject ]
]

{ #category : 'private' }
XSElementAssessment >> version [

	^ validator schema version
]
