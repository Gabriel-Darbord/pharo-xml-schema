"
I read an expression of XPath 2.0 and answer its tree of XSExpressionNode. I also check what the standard calls the static context: every prefix, variable, function and type has to be known.

I signal XSInvalidExpression for a wrong expression, and XSUnsupportedExpression for a correct one with something that this library cannot evaluate.

XSExpressionParser new parse: '@a + 1 > 2' in: XSNamespaceContext new variables: #( )
"
Class {
	#name : 'XSExpressionParser',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'context',
		'variables',
		'depth'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
XSExpressionParser class >> depthLimit [
	"How deep the parts of an expression can be nested."

	^ 100
]

{ #category : 'accessing' }
XSExpressionParser class >> functionNamespace [

	^ 'http://www.w3.org/2005/xpath-functions'
]

{ #category : 'accessing' }
XSExpressionParser class >> kindNames [
	"The tests for a kind of nodes. No function can have one of these names."

	^ #( 'node' 'text' 'comment' 'processing-instruction' 'element' 'attribute' 'document-node' 'schema-element' 'schema-attribute' )
]

{ #category : 'accessing' }
XSExpressionParser class >> reservedNames [

	^ self kindNames , #( 'item' 'if' 'typeswitch' 'empty-sequence' )
]

{ #category : 'accessing' }
XSExpressionParser class >> sizeLimit [
	"The characters of an expression."

	^ 50000
]

{ #category : 'reading' }
XSExpressionParser >> accept: aString [
	"Go behind a sign and the blanks after it, when it is here. Answer whether it was."

	(self peekIs: aString) ifFalse: [ ^ false ].
	self advance: aString size.
	self skipBlanks.
	^ true
]

{ #category : 'reading' }
XSExpressionParser >> acceptOperator: aCollection [
	"Answer the first operator of aCollection that is here, or nil. An operator that is a word has to be the whole word."

	| word |
	word := self peekWord.
	^ aCollection
		  detect: [ :each |
				  each first isLetter
					  ifTrue: [
							  each = word and: [
									  self readName.
									  true ] ]
					  ifFalse: [ (self isPartOfLongerSign: each) not and: [ self accept: each ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'reading' }
XSExpressionParser >> acceptWord: aString and: anotherString [
	"Read two words when both are here. Answer whether they were."

	| start |
	start := position.
	self peekWord = aString ifTrue: [
			self readName.
			self peekWord = anotherString ifTrue: [
					self readName.
					^ true ] ].
	position := start.
	^ false
]

{ #category : 'reading' }
XSExpressionParser >> advance: anInteger [

	position := position + anInteger
]

{ #category : 'reading' }
XSExpressionParser >> atEnd [

	^ position > source size
]

{ #category : 'parsing types' }
XSExpressionParser >> atomicTypeNamed: aName [
	"Answer the type, or nil when no atomic type has the name. Only the types that every schema has are known here."

	| type |
	aName namespace = XSName schemaNamespace ifFalse: [ ^ nil ].
	aName localName = 'untypedAtomic' ifTrue: [ ^ XSBuiltInTypes11 untypedAtomic ].
	type := XSBuiltInTypes11 types at: aName localName ifAbsent: [ ^ nil ].
	^ (type isDerivedFrom: XSBuiltInTypes11 anyAtomicType) & type isSimpleType & type isList not & (aName localName ~= 'error')
		  ifTrue: [ type ]
]

{ #category : 'parsing values' }
XSExpressionParser >> callOf: aName with: aCollection at: anInteger [

	| namespace |
	namespace := aName first ifEmpty: [ self class functionNamespace ] ifNotEmpty: [ self namespaceOf: aName first ].
	(namespace = XSName schemaNamespace and: [ aCollection size = 1 ]) ifTrue: [
			(self atomicTypeNamed: (XSName schema: aName last)) ifNotNil: [ :type |
					^ (XSCastNode on: aCollection first to: (self checkCastTo: type at: anInteger) in: context)
						  beOptional;
						  yourself ] ].
	namespace = self class functionNamespace ifTrue: [
			(XSFunctionLibrary selectorFor: aName last count: aCollection size) ifNotNil: [ :selector |
					^ (XSFunctionCall name: aName last selector: selector arguments: aCollection)
						  checkPattern;
						  yourself ] ].
	^ self
		  fail: ('There is no function {1} with {2} arguments' format: {
					   (XSName namespace: namespace localName: aName last).
					   aCollection size })
		  code: 'XPST0017'
		  at: anInteger
]

{ #category : 'parsing types' }
XSExpressionParser >> castTypeAt: anInteger [

	^ self checkCastTo: self parseAtomicType at: anInteger
]

{ #category : 'parsing types' }
XSExpressionParser >> checkCastTo: aType at: anInteger [

	aType isAnyAtomicType | (aType == (XSBuiltInTypes11 named: 'NOTATION')) ifTrue: [
		self fail: ('No value can be cast to {1}' format: { aType label }) code: 'XPST0080' at: anInteger ].
	^ aType
]

{ #category : 'parsing paths' }
XSExpressionParser >> defaultNamespaceOf: aKind [
	"An attribute without a prefix has no namespace."

	^ aKind = 'attribute'
		  ifTrue: [ '' ]
		  ifFalse: [ context elementNamespace ]
]

{ #category : 'reading names' }
XSExpressionParser >> endOfNameAt: anInteger [
	"Answer the position after the name that begins at anInteger."

	| index |
	index := anInteger.
	(index <= source size and: [ self isNameStart: (source at: index) ]) ifFalse: [ ^ index ].
	[ index <= source size and: [ self isNamePart: (source at: index) ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'reading' }
XSExpressionParser >> expect: aString [

	(self accept: aString) ifFalse: [ self failExpecting: '"' , aString , '"' ]
]

{ #category : 'reading' }
XSExpressionParser >> expectWord: aString [

	self peekWord = aString ifFalse: [ self failExpecting: aString ].
	self readName
]

{ #category : 'signaling' }
XSExpressionParser >> fail: aString code: aCode [

	^ self fail: aString code: aCode at: position
]

{ #category : 'signaling' }
XSExpressionParser >> fail: aString code: aCode at: anInteger [

	^ XSInvalidExpression signal: aCode because: ('{1}, at character {2} of the expression' format: {
				   aString.
				   anInteger })
]

{ #category : 'signaling' }
XSExpressionParser >> failExpecting: aString [

	^ self fail: ('The expression needs {1}' format: { aString }) code: 'XPST0003'
]

{ #category : 'parsing paths' }
XSExpressionParser >> isAtStep [
	"Answer whether a step begins here, and not an operator or the end."

	| character |
	character := self peek.
	character ifNil: [ ^ false ].
	(self isNameStart: character) ifTrue: [ ^ true ].
	^ '@.*$(''"0123456789' includes: character
]

{ #category : 'reading names' }
XSExpressionParser >> isFunctionCall [
	"Answer whether a name and an opening bracket are here."

	| start result |
	self peekWord ifNil: [ ^ false ].
	start := position.
	self readQualifiedName.
	result := self peek = $(.
	position := start.
	^ result
]

{ #category : 'reading names' }
XSExpressionParser >> isNamePart: aCharacter [

	^ aCharacter ~= $: and: [ XSUnicode6 nameCharacters includesCode: aCharacter asInteger ]
]

{ #category : 'reading names' }
XSExpressionParser >> isNameStart: aCharacter [

	^ aCharacter ~= $: and: [ XSUnicode6 initialNameCharacters includesCode: aCharacter asInteger ]
]

{ #category : 'reading' }
XSExpressionParser >> isPartOfLongerSign: aString [
	"The sign < is not here when the text has <<."

	^ (aString = '<' and: [ self peekIs: '<<' ]) or: [ aString = '>' and: [ self peekIs: '>>' ] ]
]

{ #category : 'reading names' }
XSExpressionParser >> isWordBefore: aString [
	"Answer whether aString comes after the word that is here."

	| start result |
	start := position.
	self rawName.
	self skipBlanks.
	result := self peekIs: aString.
	position := start.
	^ result
]

{ #category : 'reading names' }
XSExpressionParser >> namespaceOf: aPrefix [

	^ (context namespaceForPrefix: aPrefix) ifNil: [
		  self fail: ('The prefix {1} has no namespace' format: { aPrefix }) code: 'XPST0081' ]
]

{ #category : 'parsing' }
XSExpressionParser >> nested: aBlock [
	"Every pair of brackets and every expression inside of another one goes through here, so that my own stack stays small."

	| result |
	depth := depth + 1.
	depth > self class depthLimit ifTrue: [
		XSLimitReached signalFor: ('The expression has more than {1} levels' format: { self class depthLimit }) ].
	result := aBlock value.
	depth := depth - 1.
	^ result
]

{ #category : 'parsing' }
XSExpressionParser >> parse: aString in: aContext variables: aCollection [

	| result |
	aString size > self class sizeLimit ifTrue: [
		XSLimitReached signalFor: ('The expression has more than {1} characters' format: { self class sizeLimit }) ].
	source := aString.
	position := 1.
	depth := 0.
	context := aContext.
	variables := aCollection asOrderedCollection.
	self skipBlanks.
	result := self parseSequence.
	self atEnd ifFalse: [ self failExpecting: 'the end' ].
	^ result
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseAnd [

	^ self parseChain: #( 'and' ) of: XSLogicalNode with: #parseComparison
]

{ #category : 'parsing types' }
XSExpressionParser >> parseAtomicType [

	| start name |
	start := position.
	name := self readTypeName.
	^ (self atomicTypeNamed: name) ifNil: [
		  self fail: ('An expression knows no atomic type {1}' format: { name }) code: 'XPST0051' at: start ]
]

{ #category : 'parsing' }
XSExpressionParser >> parseBindingOf: aClass universal: isUniversal body: aWord [

	| name domain body result |
	self expect: '$'.
	name := self variableName.
	self expectWord: 'in'.
	domain := self parseSingle.
	variables addLast: name.
	body := (self accept: ',')
		        ifTrue: [ self nested: [ self parseBindingOf: aClass universal: isUniversal body: aWord ] ]
		        ifFalse: [
				        self expectWord: aWord.
				        self parseSingle ].
	variables removeLast.
	result := aClass variable: name domain: domain body: body.
	isUniversal ifTrue: [ result beUniversal ].
	^ result
]

{ #category : 'parsing values' }
XSExpressionParser >> parseCall [

	| start name arguments |
	start := position.
	self isFunctionCall ifFalse: [ self failExpecting: 'a value' ].
	(self class reservedNames includes: self peekWord) ifTrue: [ self failExpecting: 'a value' ].
	name := self readQualifiedName.
	self expect: '('.
	arguments := OrderedCollection new.
	(self accept: ')') ifFalse: [
			arguments add: self parseSingle.
			[ self accept: ',' ] whileTrue: [ arguments add: self parseSingle ].
			self expect: ')' ].
	^ self callOf: name with: arguments asArray at: start
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseCast [

	| result |
	result := self parseSign.
	(self acceptWord: 'cast' and: 'as') ifFalse: [ ^ result ].
	^ self parseCastOf: result with: XSCastNode
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseCastOf: aNode with: aClass [

	| start result |
	start := position.
	result := aClass on: aNode to: (self castTypeAt: start) in: context.
	(self accept: '?') ifTrue: [ result beOptional ].
	^ result
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseCastable [

	| result |
	result := self parseCast.
	(self acceptWord: 'castable' and: 'as') ifFalse: [ ^ result ].
	^ self parseCastOf: result with: XSCastableNode
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseChain: aCollection of: aClass with: aSelector [
	"Operators of the same strength. The left ones come first."

	| result |
	result := self perform: aSelector.
	[
		| operator |
		operator := (self acceptOperator: aCollection) ifNil: [ ^ result ].
		result := aClass left: result operator: operator right: (self perform: aSelector) ] repeat
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseComparison [
	"A comparison cannot be compared again without brackets."

	| left |
	left := self parseRange.
	(self acceptOperator: #( 'is' '<<' '>>' )) ifNotNil: [ :operator |
		^ XSNodeComparisonNode left: left operator: operator right: self parseRange ].
	(self acceptOperator: #( '!=' '<=' '>=' '=' '<' '>' )) ifNotNil: [ :operator |
		^ XSComparisonNode left: left operator: operator right: self parseRange ].
	(self acceptOperator: #( 'eq' 'ne' 'lt' 'le' 'gt' 'ge' )) ifNotNil: [ :operator |
		^ XSValueComparisonNode left: left operator: operator right: self parseRange ].
	^ left
]

{ #category : 'parsing' }
XSExpressionParser >> parseConditional [

	| condition consequence |
	self readName.
	self expect: '('.
	condition := self parseSequence.
	self expect: ')'.
	self expectWord: 'then'.
	consequence := self parseSingle.
	self expectWord: 'else'.
	^ XSConditionalNode if: condition then: consequence else: self parseSingle
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseIntersection [

	^ self parseChain: #( 'intersect' 'except' ) of: XSSetNode with: #parseTypeTest
]

{ #category : 'parsing types' }
XSExpressionParser >> parseItemTest [

	self isFunctionCall ifFalse: [ ^ XSAtomTest type: self parseAtomicType ].
	self peekWord = 'item' ifTrue: [
			self readName.
			self expect: '('.
			self expect: ')'.
			^ XSItemTest new ].
	(self class kindNames includes: self peekWord) ifTrue: [ ^ self parseKindTest ].
	^ self failExpecting: 'a type'
]

{ #category : 'parsing types' }
XSExpressionParser >> parseKindTest [

	| kind result |
	kind := self readName.
	self expect: '('.
	(self accept: ')') ifTrue: [ ^ XSNodeTest kind: (kind = 'node' ifFalse: [ kind ]) name: nil ].
	(#( 'node' 'text' 'comment' ) includes: kind) ifTrue: [ self failExpecting: '")"' ].
	(#( 'schema-element' 'schema-attribute' ) includes: kind) ifTrue: [
		self fail: 'An expression knows no declarations of the schema' code: 'XPST0008' ].
	kind = 'processing-instruction' ifTrue: [
			(self peek = $" or: [ self peek = $' ])
				ifTrue: [ self readString ]
				ifFalse: [ self readName ].
			result := XSNodeTest kind: kind name: nil ].
	kind = 'document-node' ifTrue: [
			(#( 'element' 'schema-element' ) includes: self peekWord) ifFalse: [ self failExpecting: 'element' ].
			self parseKindTest.
			result := XSNodeTest kind: kind name: nil ].
	result ifNil: [ result := self parseTypedTestOf: kind ].
	self expect: ')'.
	^ result
]

{ #category : 'parsing' }
XSExpressionParser >> parseLoop: aClass body: aWord [
	"Several variables are loops inside of each other. Each variable is known after its own domain."

	| isUniversal |
	isUniversal := self peekWord = 'every'.
	self readName.
	^ self parseBindingOf: aClass universal: isUniversal body: aWord
]

{ #category : 'parsing types' }
XSExpressionParser >> parseNameOf: aKind [

	| name |
	name := self readQualifiedName.
	^ XSNameTest
		  namespace: (name first ifEmpty: [ self defaultNamespaceOf: aKind ] ifNotEmpty: [ self namespaceOf: name first ])
		  localName: name last
]

{ #category : 'parsing paths' }
XSExpressionParser >> parseNameTestOn: aKind [
	"One of: name, prefix:name, prefix:*, *:name, *"

	| prefix local |
	(self peekIs: '*:') ifTrue: [
			self advance: 2.
			local := self rawName.
			self skipBlanks.
			^ XSNameTest namespace: nil localName: local ].
	(self accept: '*') ifTrue: [ ^ XSNameTest namespace: nil localName: nil ].
	prefix := self rawName.
	(self peek = $: and: [ (self peekIs: '::') not ]) ifFalse: [
			self skipBlanks.
			^ XSNameTest namespace: (self defaultNamespaceOf: aKind) localName: prefix ].
	self advance: 1.
	local := self peek = $*
		         ifFalse: [ self rawName ]
		         ifTrue: [
				         self advance: 1.
				         nil ].
	self skipBlanks.
	^ XSNameTest namespace: (self namespaceOf: prefix) localName: local
]

{ #category : 'parsing paths' }
XSExpressionParser >> parseNodeTestOn: aKind [
	"Read a name, which stands for a node of a kind, or a test for another kind."

	(self isFunctionCall and: [ self class kindNames includes: self peekWord ]) ifTrue: [ ^ self parseKindTest ].
	^ (XSNodeTest kind: aKind name: (self parseNameTestOn: aKind))
		  beNameTest;
		  yourself
]

{ #category : 'parsing values' }
XSExpressionParser >> parseNumber [

	| start digits fraction exponent sign value |
	start := position.
	digits := self readDigits.
	self peek = $. ifTrue: [
			self advance: 1.
			fraction := self readDigits ].
	(self peek = $e or: [ self peek = $E ]) ifTrue: [
			self advance: 1.
			sign := (self peek = $- or: [ self peek = $+ ])
				        ifTrue: [
						        self advance: 1.
						        source at: position - 1 ]
				        ifFalse: [ $+ ].
			exponent := self readDigits.
			exponent ifEmpty: [ self failExpecting: 'a digit' ] ].
	(self peek isNotNil and: [ self isNameStart: self peek ]) ifTrue: [ self failExpecting: 'a space after the number' ].
	value := source copyFrom: start to: position - 1.
	self skipBlanks.
	exponent ifNotNil: [ ^ XSLiteralNode value: (XSBuiltInTypes11 double typedValueFrom: value) ].
	fraction ifNotNil: [ ^ XSLiteralNode value: (XSBuiltInTypes11 decimal typedValueFrom: value) ].
	^ XSLiteralNode value: (XSSimpleValue integer: value asInteger)
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseOr [

	^ self parseChain: #( 'or' ) of: XSLogicalNode with: #parseAnd
]

{ #category : 'parsing paths' }
XSExpressionParser >> parsePath [

	| result |
	(self accept: '//') ifTrue: [ ^ self parseStepsAfter: (self path: XSRootNode new with: self stepToDescendants) ].
	(self accept: '/') ifTrue: [
			^ self isAtStep
				  ifTrue: [ self parseStepsAfter: XSRootNode new ]
				  ifFalse: [ XSRootNode new ] ].
	result := self parseStep.
	^ self parseSlashesAfter: result
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseProduct [

	^ self parseChain: #( '*' 'div' 'idiv' 'mod' ) of: XSArithmeticNode with: #parseUnion
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseRange [

	| left |
	left := self parseSum.
	^ (self acceptOperator: #( 'to' ))
		  ifNil: [ left ]
		  ifNotNil: [ :operator | XSRangeNode left: left operator: operator right: self parseSum ]
]

{ #category : 'parsing' }
XSExpressionParser >> parseSequence [
	"One expression, or several ones with commas."

	| parts |
	parts := OrderedCollection with: self parseSingle.
	[ self accept: ',' ] whileTrue: [ parts add: self parseSingle ].
	^ parts size = 1
		  ifTrue: [ parts first ]
		  ifFalse: [ XSSequenceNode parts: parts asArray ]
]

{ #category : 'parsing types' }
XSExpressionParser >> parseSequenceType [

	| test |
	(self peekWord = 'empty-sequence' and: [ self isFunctionCall ]) ifTrue: [
			self readName.
			self expect: '('.
			self expect: ')'.
			^ XSSequenceType empty ].
	test := self parseItemTest.
	#( $? $* $+ ) do: [ :each | (self accept: each asString) ifTrue: [ ^ XSSequenceType test: test occurrence: each ] ].
	^ XSSequenceType test: test occurrence: nil
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseSign [
	"Any number of signs can stand before a value."

	| isNegative hasSign result |
	isNegative := hasSign := false.
	[ self peek = $- or: [ self peek = $+ ] ] whileTrue: [
			self peek = $- ifTrue: [ isNegative := isNegative not ].
			hasSign := true.
			self advance: 1.
			self skipBlanks ].
	result := self parsePath.
	hasSign ifFalse: [ ^ result ].
	result := XSNegationNode on: result.
	^ isNegative
		  ifTrue: [ result ]
		  ifFalse: [ XSNegationNode on: result ]
]

{ #category : 'parsing' }
XSExpressionParser >> parseSingle [

	^ self nested: [
			  | word |
			  word := self peekWord.
			  (word = 'for' and: [ self isWordBefore: '$' ])
				  ifTrue: [ self parseLoop: XSLoopNode body: 'return' ]
				  ifFalse: [
						  ((word = 'some' or: [ word = 'every' ]) and: [ self isWordBefore: '$' ])
							  ifTrue: [ self parseLoop: XSQuantifiedNode body: 'satisfies' ]
							  ifFalse: [
									  (word = 'if' and: [ self isWordBefore: '(' ])
										  ifTrue: [ self parseConditional ]
										  ifFalse: [ self parseOr ] ] ] ]
]

{ #category : 'parsing paths' }
XSExpressionParser >> parseSlashesAfter: aNode [

	| result |
	result := aNode.
	[
		(self accept: '//')
			ifTrue: [ result := self path: (self path: result with: self stepToDescendants) with: self parseStep ]
			ifFalse: [
					(self accept: '/') ifFalse: [ ^ result ].
					result := self path: result with: self parseStep ] ] repeat
]

{ #category : 'parsing paths' }
XSExpressionParser >> parseStep [
	"A step along an axis, or any other value. Both can have predicates."

	| result |
	result := self parseStepAlongAxis ifNil: [ self parseValue ].
	[ self accept: '[' ] whileTrue: [
			result := XSFilterNode on: result predicate: self parseSequence.
			self expect: ']' ].
	^ result
]

{ #category : 'parsing paths' }
XSExpressionParser >> parseStepAlongAxis [
	"Answer nil when no such step is here."

	| word |
	(self accept: '..') ifTrue: [ ^ XSStepNode axis: 'parent' test: XSNodeTest any ].
	(self accept: '@') ifTrue: [ ^ XSStepNode axis: 'attribute' test: (self parseNodeTestOn: 'attribute') ].
	self peek = $* ifTrue: [ ^ XSStepNode axis: 'child' test: (self parseNodeTestOn: 'element') ].
	word := self peekWord ifNil: [ ^ nil ].
	(self isWordBefore: '::') ifTrue: [ ^ self parseStepOn: word ].
	(self isFunctionCall and: [ (self class kindNames includes: word) not ]) ifTrue: [ ^ nil ].
	^ (#( 'attribute' 'schema-attribute' ) includes: word) & self isFunctionCall
		  ifTrue: [ XSStepNode axis: 'attribute' test: (self parseNodeTestOn: 'attribute') ]
		  ifFalse: [ XSStepNode axis: 'child' test: (self parseNodeTestOn: 'element') ]
]

{ #category : 'parsing paths' }
XSExpressionParser >> parseStepOn: anAxis [

	anAxis = 'namespace' ifTrue: [ self fail: 'The axis namespace does not exist here' code: 'XPST0010' ].
	(XSStepNode axes includesKey: anAxis) ifFalse: [ self fail: ('There is no axis {1}' format: { anAxis }) code: 'XPST0003' ].
	self readName.
	self expect: '::'.
	^ XSStepNode axis: anAxis test: (self parseNodeTestOn: (anAxis = 'attribute'
				    ifTrue: [ 'attribute' ]
				    ifFalse: [ 'element' ]))
]

{ #category : 'parsing paths' }
XSExpressionParser >> parseStepsAfter: aNode [

	^ self parseSlashesAfter: (self path: aNode with: self parseStep)
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseSum [

	^ self parseChain: #( '+' '-' ) of: XSArithmeticNode with: #parseProduct
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseTreat [

	| result |
	result := self parseCastable.
	(self acceptWord: 'treat' and: 'as') ifFalse: [ ^ result ].
	^ XSTreatNode on: result type: self parseSequenceType
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseTypeTest [

	| result |
	result := self parseTreat.
	(self acceptWord: 'instance' and: 'of') ifFalse: [ ^ result ].
	^ XSTypeTestNode on: result type: self parseSequenceType
]

{ #category : 'parsing types' }
XSExpressionParser >> parseTypedTestOf: aKind [
	"The name and the type of an element or an attribute. The star stands for every name."

	| result start name |
	result := XSNodeTest kind: aKind name: ((self accept: '*')
			           ifTrue: [ nil ]
			           ifFalse: [ self parseNameOf: aKind ]).
	(self accept: ',') ifFalse: [ ^ result ].
	start := position.
	name := self readTypeName.
	^ result
		  type: (self typeTestFor: name of: aKind at: start) allowsNil: (aKind = 'element' and: [ self accept: '?' ]);
		  yourself
]

{ #category : 'parsing operators' }
XSExpressionParser >> parseUnion [

	| result |
	result := self parseIntersection.
	[ (self acceptOperator: #( 'union' '|' )) isNotNil ] whileTrue: [
		result := XSSetNode left: result operator: 'union' right: self parseIntersection ].
	^ result
]

{ #category : 'parsing values' }
XSExpressionParser >> parseValue [

	| character result |
	character := self peek.
	character ifNil: [ self failExpecting: 'a value' ].
	(character = $" or: [ character = $' ]) ifTrue: [ ^ XSLiteralNode value: (XSSimpleValue string: self readString) ].
	(self accept: '$') ifTrue: [ ^ self parseVariable ].
	(self accept: '(') ifTrue: [
			(self accept: ')') ifTrue: [ ^ XSSequenceNode parts: #(  ) ].
			result := self parseSequence.
			self expect: ')'.
			^ result ].
	(character isDigit or: [ character = $. and: [ (self peekAt: 1) isNotNil and: [ (self peekAt: 1) isDigit ] ] ]) ifTrue: [
		^ self parseNumber ].
	(self accept: '.') ifTrue: [ ^ XSContextItemNode new ].
	(self isNameStart: character) ifTrue: [ ^ self parseCall ].
	^ self failExpecting: 'a value'
]

{ #category : 'parsing values' }
XSExpressionParser >> parseVariable [

	| start name |
	start := position.
	name := self variableName.
	(variables includes: name) ifFalse: [ self fail: ('There is no variable ${1}' format: { name }) code: 'XPST0008' at: start ].
	^ XSVariableNode name: name
]

{ #category : 'parsing paths' }
XSExpressionParser >> path: aNode with: anotherNode [

	^ XSPathNode left: aNode operator: '/' right: anotherNode
]

{ #category : 'reading' }
XSExpressionParser >> peek [

	^ self peekAt: 0
]

{ #category : 'reading' }
XSExpressionParser >> peekAt: anInteger [

	^ source at: position + anInteger ifAbsent: [ nil ]
]

{ #category : 'reading' }
XSExpressionParser >> peekIs: aString [

	^ position + aString size - 1 <= source size and: [
		  (1 to: aString size) allSatisfy: [ :index | (source at: position + index - 1) = (aString at: index) ] ]
]

{ #category : 'reading names' }
XSExpressionParser >> peekWord [
	"Answer the name here, without a prefix after it, or nil."

	| end |
	end := self endOfNameAt: position.
	^ end > position ifTrue: [ source copyFrom: position to: end - 1 ]
]

{ #category : 'reading names' }
XSExpressionParser >> rawName [
	"Read a name without a prefix, but not the blanks after it."

	| name |
	name := self peekWord ifNil: [ self failExpecting: 'a name' ].
	self advance: name size.
	^ name
]

{ #category : 'reading names' }
XSExpressionParser >> readDigits [

	| start |
	start := position.
	[ self peek isNotNil and: [ self peek between: $0 and: $9 ] ] whileTrue: [ self advance: 1 ].
	^ source copyFrom: start to: position - 1
]

{ #category : 'reading names' }
XSExpressionParser >> readName [

	| name |
	name := self rawName.
	self skipBlanks.
	^ name
]

{ #category : 'reading names' }
XSExpressionParser >> readQualifiedName [
	"Answer the prefix, which can be empty, and the local name."

	| first |
	first := self rawName.
	(self peek = $: and: [ (self peekAt: 1) isNotNil and: [ self isNameStart: (self peekAt: 1) ] ]) ifFalse: [
			self skipBlanks.
			^ {
				  ''.
				  first } ].
	self advance: 1.
	^ {
		  first.
		  self readName }
]

{ #category : 'reading names' }
XSExpressionParser >> readString [
	"The quote itself is written twice inside of the string."

	| quote |
	quote := self peek.
	self advance: 1.
	^ String streamContents: [ :stream |
			  [
				  self atEnd ifTrue: [ self failExpecting: 'the end of the string' ].
				  self peek = quote and: [ (self peekAt: 1) ~= quote ] ] whileFalse: [
					  stream nextPut: self peek.
					  self advance: (self peek = quote
							   ifTrue: [ 2 ]
							   ifFalse: [ 1 ]) ].
			  self advance: 1.
			  self skipBlanks ]
]

{ #category : 'parsing types' }
XSExpressionParser >> readTypeName [

	| name |
	name := self readQualifiedName.
	^ XSName
		  namespace: (name first ifEmpty: [ context elementNamespace ] ifNotEmpty: [ self namespaceOf: name first ])
		  localName: name last
]

{ #category : 'reading' }
XSExpressionParser >> skipBlanks [
	"Comments can be nested."

	[
		(self peek isNotNil and: [ ' 	' includes: self peek ]) | (self peek = Character cr) | (self peek = Character lf)
			ifTrue: [ self advance: 1 ]
			ifFalse: [
					(self peekIs: '(:') ifFalse: [ ^ self ].
					self skipComment ] ] repeat
]

{ #category : 'reading' }
XSExpressionParser >> skipComment [

	| level |
	level := 0.
	[
		self atEnd ifTrue: [ self failExpecting: 'the end of the comment' ].
		(self peekIs: '(:')
			ifTrue: [
					level := level + 1.
					self advance: 2 ]
			ifFalse: [
					(self peekIs: ':)')
						ifTrue: [
								level := level - 1.
								self advance: 2 ]
						ifFalse: [ self advance: 1 ] ].
		level = 0 ] whileFalse
]

{ #category : 'parsing paths' }
XSExpressionParser >> stepToDescendants [

	^ XSStepNode axis: 'descendant-or-self' test: XSNodeTest any
]

{ #category : 'parsing types' }
XSExpressionParser >> typeTestFor: aName of: aKind at: anInteger [
	"Answer a block that decides whether a node has the type. A node without a type is of the type untyped, or untypedAtomic for an attribute."

	| type untyped |
	untyped := aKind = 'element'
		           ifTrue: [ 'untyped' ]
		           ifFalse: [ 'untypedAtomic' ].
	aName = (XSName schema: 'anyType') ifTrue: [ ^ [ :node | true ] ].
	aName = (XSName schema: untyped) ifTrue: [ ^ [ :node | node type isNil ] ].
	(aKind = 'attribute' and: [ #( 'anySimpleType' 'anyAtomicType' ) includes: aName localName ]) ifTrue: [
			aName namespace = XSName schemaNamespace ifTrue: [
					type := XSBuiltInTypes11 named: aName localName.
					^ [ :node | node type isNil or: [ node type isDerivedFrom: type ] ] ] ].
	type := (aName namespace = XSName schemaNamespace
		         ifTrue: [ XSBuiltInTypes11 types at: aName localName ifAbsent: [ nil ] ]
		         ifFalse: [ nil ]) ifNil: [
		        self fail: ('An expression knows no type {1}' format: { aName }) code: 'XPST0008' at: anInteger ].
	^ [ :node | node type isNotNil and: [ node type isDerivedFrom: type ] ]
]

{ #category : 'parsing values' }
XSExpressionParser >> variableName [
	"Answer the name with its namespace, because two prefixes can stand for the same one."

	| name |
	name := self readQualifiedName.
	^ (name first
		   ifEmpty: [ XSName localName: name last ]
		   ifNotEmpty: [ XSName namespace: (self namespaceOf: name first) localName: name last ]) asString
]
