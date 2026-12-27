"
I hold the functions of XPath that this library supports. Each one is a method with a pragma, which gives its name and the least and the greatest number of arguments. A method answers a sequence of items.

I also know the names of the functions that the standard has and that I do not support. An expression with one of them gives an XSUnsupportedExpression.

XSFunctionLibrary supportedNames
"
Class {
	#name : 'XSFunctionLibrary',
	#superclass : 'Object',
	#instVars : [
		'call',
		'focus'
	],
	#classInstVars : [
		'entries'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
XSFunctionLibrary class >> codepointCollation [

	^ 'http://www.w3.org/2005/xpath-functions/collation/codepoint'
]

{ #category : 'accessing' }
XSFunctionLibrary class >> entries [
	"The functions that my methods implement: a dictionary of the name with the selector, and the least and the greatest number of arguments."

	^ entries ifNil: [ entries := self readEntries ]
]

{ #category : 'instance creation' }
XSFunctionLibrary class >> for: aCall in: aFocus [

	^ self new setCall: aCall focus: aFocus
]

{ #category : 'private' }
XSFunctionLibrary class >> readEntries [

	| result |
	result := Dictionary new.
	(Pragma allNamed: #function:from:to: in: self) do: [ :each |
			result at: (each argumentAt: 1) put: {
					each methodSelector.
					(each argumentAt: 2).
					(each argumentAt: 3) } ].
	^ result
]

{ #category : 'initialization' }
XSFunctionLibrary class >> reset [

	<script>
	entries := nil
]

{ #category : 'accessing' }
XSFunctionLibrary class >> selectorFor: aString count: anInteger [
	"Answer the method for a function with a number of arguments, or nil when the standard has no such function."

	self entries at: aString ifPresent: [ :entry | ^ (anInteger between: (entry at: 2) and: (entry at: 3)) ifTrue: [ entry first ] ].
	(self unsupportedNames includes: aString) ifTrue: [ XSUnsupportedExpression signalFor: 'the function ' , aString ].
	^ nil
]

{ #category : 'accessing' }
XSFunctionLibrary class >> supportedNames [

	^ self entries keys asArray sort
]

{ #category : 'accessing' }
XSFunctionLibrary class >> unsupportedNames [
	"The functions of the standard that no method here implements."

	^ #( 'base-uri' 'collection' 'deep-equal' 'document-uri' 'element-with-id' 'encode-for-uri' 'escape-html-uri' 'id' 'idref'
	     'iri-to-uri' 'lang' 'normalize-unicode' 'replace' 'resolve-uri' 'static-base-uri' 'tokenize' 'trace' )
]

{ #category : 'numbers' }
XSFunctionLibrary >> abs [

	<function: 'abs' from: 1 to: 1>
	^ self numberWith: [ :value | value abs ]
]

{ #category : 'dates' }
XSFunctionLibrary >> adjust: aTypeName [
	"Without a second argument the time zone becomes UTC. An empty one takes the time zone away."

	| atom zone |
	atom := self atomAt: 1 as: aTypeName.
	atom ifNil: [ ^ self none ].
	zone := (self has: 2)
		        ifFalse: [ 0 ]
		        ifTrue: [ (self atomAt: 2 as: 'dayTimeDuration') ifNotNil: [ :duration | duration value seconds / 60 ] ].
	(zone isNil or: [ zone isInteger and: [ zone abs <= 840 ] ]) ifFalse: [
		XSExpressionError signal: 'FODT0003' because: 'The time zone is wrong' ].
	^ { (XSSimpleValue type: (XSBuiltInTypes11 named: aTypeName) value: (atom value inTimeZone: zone)) }
]

{ #category : 'dates' }
XSFunctionLibrary >> adjustDateTimeToTimezone [

	<function: 'adjust-dateTime-to-timezone' from: 1 to: 2>
	^ self adjust: 'dateTime'
]

{ #category : 'dates' }
XSFunctionLibrary >> adjustDateToTimezone [

	<function: 'adjust-date-to-timezone' from: 1 to: 2>
	^ self adjust: 'date'
]

{ #category : 'dates' }
XSFunctionLibrary >> adjustTimeToTimezone [

	<function: 'adjust-time-to-timezone' from: 1 to: 2>
	^ self adjust: 'time'
]

{ #category : 'arguments' }
XSFunctionLibrary >> atomAt: anInteger as: aTypeName [

	^ self convert: (self onlyAtomOf: (self atoms: anInteger)) to: aTypeName
]

{ #category : 'arguments' }
XSFunctionLibrary >> atomOrCurrent: anInteger [
	"The value of an argument. When it is not there, that of the current item."

	^ self onlyAtomOf: ((self has: anInteger)
			   ifTrue: [ self atoms: anInteger ]
			   ifFalse: [ call atomsOf: { focus item } in: focus ])
]

{ #category : 'arguments' }
XSFunctionLibrary >> atoms: anInteger [

	^ (call parts at: anInteger) atomsIn: focus
]

{ #category : 'totals' }
XSFunctionLibrary >> avg [

	<function: 'avg' from: 1 to: 1>
	| atoms |
	atoms := self totalAtoms.
	atoms ifEmpty: [ ^ self none ].
	^ { ((XSArithmeticNode left: nil operator: 'div' right: nil) apply: (self totalOf: atoms) to: (XSSimpleValue integer: atoms size)) }
]

{ #category : 'conditions' }
XSFunctionLibrary >> boolean [

	<function: 'boolean' from: 1 to: 1>
	^ self boolean: (call parts first isTrueIn: focus)
]

{ #category : 'results' }
XSFunctionLibrary >> boolean: aBoolean [

	^ { (XSSimpleValue boolean: aBoolean) }
]

{ #category : 'numbers' }
XSFunctionLibrary >> ceiling [

	<function: 'ceiling' from: 1 to: 1>
	^ self wholeNumberWith: [ :value | value ceiling ]
]

{ #category : 'strings' }
XSFunctionLibrary >> characterFor: anInteger [
	"Only the characters of XML are allowed."

	((#( 9 10 13 ) includes: anInteger) or: [
			 (anInteger between: 16r20 and: 16rD7FF) or: [
				 (anInteger between: 16rE000 and: 16rFFFD) or: [ anInteger between: 16r10000 and: 16r10FFFF ] ] ]) ifFalse: [
		XSExpressionError signal: 'FOCH0001' because: ('No character has the number {1}' format: { anInteger }) ].
	^ Character value: anInteger
]

{ #category : 'arguments' }
XSFunctionLibrary >> checkCollation: anInteger [
	"Strings can only be compared by the numbers of their characters here."

	(self has: anInteger) ifFalse: [ ^ self ].
	(self requiredAt: anInteger as: 'string') value = self class codepointCollation ifFalse: [
		XSExpressionError signal: 'FOCH0002' because: 'The function does not know this collation' ]
]

{ #category : 'sequences' }
XSFunctionLibrary >> checkedItems: aBlock code: aCode [

	| items |
	items := self items: 1.
	(aBlock value: items size) ifFalse: [ XSExpressionError signal: aCode because: 'The sequence has a wrong number of items' ].
	^ items
]

{ #category : 'strings' }
XSFunctionLibrary >> codepointEqual [

	<function: 'codepoint-equal' from: 2 to: 2>
	| first second |
	first := self atomAt: 1 as: 'string'.
	second := self atomAt: 2 as: 'string'.
	(first isNil or: [ second isNil ]) ifTrue: [ ^ self none ].
	^ self boolean: first value = second value
]

{ #category : 'strings' }
XSFunctionLibrary >> codepointsToString [

	<function: 'codepoints-to-string' from: 1 to: 1>
	^ self string: ((self atoms: 1) collect: [ :each | self characterFor: (self convert: each to: 'integer') value ] as: String)
]

{ #category : 'strings' }
XSFunctionLibrary >> compare [

	<function: 'compare' from: 2 to: 3>
	| first second |
	self checkCollation: 3.
	first := self atomAt: 1 as: 'string'.
	second := self atomAt: 2 as: 'string'.
	(first isNil or: [ second isNil ]) ifTrue: [ ^ self none ].
	^ self integer: (first orderWith: second)
]

{ #category : 'strings' }
XSFunctionLibrary >> concat [
	"Every value has a string here."

	<function: 'concat' from: 2 to: 1000>
	| strings |
	strings := (1 to: call parts size) collect: [ :index |
		           (self onlyAtomOf: (self atoms: index)) ifNil: [ '' ] ifNotNil: [ :atom | atom string ] ].
	^ self joined: strings with: ''
]

{ #category : 'strings' }
XSFunctionLibrary >> contains [

	<function: 'contains' from: 2 to: 3>
	self checkCollation: 3.
	^ self boolean: ((self stringAt: 2) in: [ :part | part isEmpty or: [ (self stringAt: 1) includesSubstring: part ] ])
]

{ #category : 'arguments' }
XSFunctionLibrary >> convert: anAtom to: aTypeName [
	"Answer the value as the type of an argument. A value without a type is cast. Nil stays nil."

	| type |
	anAtom ifNil: [ ^ nil ].
	type := XSBuiltInTypes11 named: aTypeName.
	anAtom isUntyped ifTrue: [ ^ (XSCaster to: type) cast: anAtom ].
	(anAtom type isDerivedFrom: type) ifTrue: [ ^ anAtom ].
	(aTypeName = 'string' and: [ anAtom isStringLike ]) ifTrue: [ ^ XSSimpleValue string: anAtom value ].
	^ XSExpressionError signal: 'XPTY0004' because: ('The function needs a value of {1} and not of {2}' format: {
				   type label.
				   anAtom type label })
]

{ #category : 'sequences' }
XSFunctionLibrary >> count [

	<function: 'count' from: 1 to: 1>
	^ self integer: (self items: 1) size
]

{ #category : 'dates' }
XSFunctionLibrary >> currentDate [

	<function: 'current-date' from: 0 to: 0>
	^ { ((XSCaster to: XSBuiltInTypes11 date) cast: focus evaluation now) }
]

{ #category : 'dates' }
XSFunctionLibrary >> currentDateTime [

	<function: 'current-dateTime' from: 0 to: 0>
	^ { focus evaluation now }
]

{ #category : 'dates' }
XSFunctionLibrary >> currentTime [

	<function: 'current-time' from: 0 to: 0>
	^ { ((XSCaster to: (XSBuiltInTypes11 named: 'time')) cast: focus evaluation now) }
]

{ #category : 'sequences' }
XSFunctionLibrary >> data [

	<function: 'data' from: 1 to: 1>
	^ self atoms: 1
]

{ #category : 'dates' }
XSFunctionLibrary >> dateTime [

	<function: 'dateTime' from: 2 to: 2>
	| date time value zone |
	date := self atomAt: 1 as: 'date'.
	time := self atomAt: 2 as: 'time'.
	(date isNil or: [ time isNil ]) ifTrue: [ ^ self none ].
	zone := date value offset ifNil: [ time value offset ].
	(time value offset isNil or: [ zone = time value offset ]) ifFalse: [
		XSExpressionError signal: 'FORG0008' because: 'The date and the time have different time zones' ].
	value := date value withTemplate: 'Y-M-DTt'.
	value
		hour: time value hour minute: time value minute second: time value second;
		offset: zone.
	^ { (XSSimpleValue type: XSBuiltInTypes11 dateTime value: value) }
]

{ #category : 'dates' }
XSFunctionLibrary >> dayFromDate [

	<function: 'day-from-date' from: 1 to: 1>
	^ self part: #day of: 'date'
]

{ #category : 'dates' }
XSFunctionLibrary >> dayFromDateTime [

	<function: 'day-from-dateTime' from: 1 to: 1>
	^ self part: #day of: 'dateTime'
]

{ #category : 'durations' }
XSFunctionLibrary >> daysFromDuration [

	<function: 'days-from-duration' from: 1 to: 1>
	^ self durationPart: [ :value | self integer: (value seconds quo: 86400) ]
]

{ #category : 'context' }
XSFunctionLibrary >> defaultCollation [

	<function: 'default-collation' from: 0 to: 0>
	^ self string: self class codepointCollation
]

{ #category : 'sequences' }
XSFunctionLibrary >> distinctValues [

	<function: 'distinct-values' from: 1 to: 2>
	| groups |
	self checkCollation: 2.
	groups := Dictionary new.
	^ Array streamContents: [ :stream |
			  (self atoms: 1) do: [ :each |
					  | group |
					  focus charge: 1.
					  group := groups at: each equalityKey ifAbsentPut: [ OrderedCollection new ].
					  (group anySatisfy: [ :other | each isEqualTo: other ]) ifFalse: [
							  group add: each.
							  stream nextPut: each ] ] ]
]

{ #category : 'context' }
XSFunctionLibrary >> doc [
	"An expression can never read a document, because that would need a file or the network. The standard makes this an error."

	<function: 'doc' from: 1 to: 1>
	^ (self atomAt: 1 as: 'string')
		  ifNil: [ self none ]
		  ifNotNil: [ XSExpressionError signal: 'FODC0002' because: 'An expression cannot read another document' ]
]

{ #category : 'context' }
XSFunctionLibrary >> docAvailable [

	<function: 'doc-available' from: 1 to: 1>
	self atomAt: 1 as: 'string'.
	^ self boolean: false
]

{ #category : 'dates' }
XSFunctionLibrary >> durationPart: aBlock [

	| atom |
	atom := self atomAt: 1 as: 'duration'.
	atom ifNil: [ ^ self none ].
	^ aBlock value: atom value
]

{ #category : 'arguments' }
XSFunctionLibrary >> elementAt: anInteger [

	| node |
	node := self nodeOrCurrent: anInteger.
	(node isNotNil and: [ node kind = 'element' ]) ifFalse: [
		XSExpressionError signal: 'XPTY0004' because: 'The function needs an element' ].
	^ node
]

{ #category : 'sequences' }
XSFunctionLibrary >> empty [

	<function: 'empty' from: 1 to: 1>
	^ self boolean: (self items: 1) isEmpty
]

{ #category : 'strings' }
XSFunctionLibrary >> endsWith [

	<function: 'ends-with' from: 2 to: 3>
	self checkCollation: 3.
	^ self boolean: ((self stringAt: 2) in: [ :part | part isEmpty or: [ (self stringAt: 1) endsWith: part ] ])
]

{ #category : 'numbers' }
XSFunctionLibrary >> evenFrom: aNumber [
	"Answer the nearest integer. A number half way between two goes to the even one."

	| result |
	result := (aNumber + (1 / 2)) floor.
	^ (result - aNumber = (1 / 2) and: [ result odd ])
		  ifTrue: [ result - 1 ]
		  ifFalse: [ result ]
]

{ #category : 'sequences' }
XSFunctionLibrary >> exactlyOne [

	<function: 'exactly-one' from: 1 to: 1>
	^ self checkedItems: [ :size | size = 1 ] code: 'FORG0005'
]

{ #category : 'sequences' }
XSFunctionLibrary >> exists [

	<function: 'exists' from: 1 to: 1>
	^ self boolean: (self items: 1) isNotEmpty
]

{ #category : 'totals' }
XSFunctionLibrary >> extremeWith: aSign [
	"Of numbers of several kinds, the less exact kind is that of the result. When one of them is NaN, the result is NaN too."

	| atoms result rank |
	self checkCollation: 2.
	atoms := self totalAtoms.
	atoms ifEmpty: [ ^ self none ].
	atoms := atoms collect: [ :each |
			         each isStringLike
				         ifTrue: [ XSSimpleValue string: each value ]
				         ifFalse: [ each ] ].
	result := atoms first.
	atoms do: [ :each |
			focus charge: 1.
			((each isSameFamilyAs: result) and: [ each isOrderedWith: result ]) ifFalse: [
				XSExpressionError signal: 'FORG0006' because: 'The function needs values that have an order' ].
			(each orderWith: result)
				ifNil: [ result := (each orderWith: each) ifNil: [ each ] ifNotNil: [ result ] ]
				ifNotNil: [ :order | order = aSign ifTrue: [ result := each ] ] ].
	result isNumeric ifFalse: [ ^ { result } ].
	rank := atoms detectMax: [ :each | each type primitive rank ].
	^ { (result type primitive rank = rank type primitive rank
		   ifTrue: [ result ]
		   ifFalse: [ (XSCaster to: (XSBuiltInTypes11 named: rank primitiveName)) cast: result ]) }
]

{ #category : 'conditions' }
XSFunctionLibrary >> falseValue [

	<function: 'false' from: 0 to: 0>
	^ self boolean: false
]

{ #category : 'numbers' }
XSFunctionLibrary >> floor [

	<function: 'floor' from: 1 to: 1>
	^ self wholeNumberWith: [ :value | value floor ]
]

{ #category : 'arguments' }
XSFunctionLibrary >> has: anInteger [

	^ anInteger <= call parts size
]

{ #category : 'dates' }
XSFunctionLibrary >> hoursFromDateTime [

	<function: 'hours-from-dateTime' from: 1 to: 1>
	^ self part: #hour of: 'dateTime'
]

{ #category : 'durations' }
XSFunctionLibrary >> hoursFromDuration [

	<function: 'hours-from-duration' from: 1 to: 1>
	^ self durationPart: [ :value | self integer: ((value seconds rem: 86400) quo: 3600) ]
]

{ #category : 'dates' }
XSFunctionLibrary >> hoursFromTime [

	<function: 'hours-from-time' from: 1 to: 1>
	^ self part: #hour of: 'time'
]

{ #category : 'dates' }
XSFunctionLibrary >> implicitTimezone [

	<function: 'implicit-timezone' from: 0 to: 0>
	^ { (XSSimpleValue dayTimeDuration: 0) }
]

{ #category : 'names' }
XSFunctionLibrary >> inScopePrefixes [

	<function: 'in-scope-prefixes' from: 1 to: 1>
	| prefixes |
	prefixes := (self elementAt: 1) context namespaces associations
		            reject: [ :each | each value isEmptyOrNil or: [ each key = 'xml' ] ]
		            thenCollect: [ :each | XSSimpleValue string: each key ].
	^ prefixes asArray copyWith: (XSSimpleValue string: 'xml')
]

{ #category : 'sequences' }
XSFunctionLibrary >> indexOf [

	<function: 'index-of' from: 2 to: 3>
	| wanted |
	self checkCollation: 3.
	wanted := self onlyAtomOf: (self atoms: 2).
	wanted ifNil: [ XSExpressionError signal: 'XPTY0004' because: 'The function needs a value to look for' ].
	^ Array streamContents: [ :stream |
			  (self atoms: 1) doWithIndex: [ :each :index |
					  focus charge: 1.
					  (each isEqualTo: wanted) ifTrue: [ stream nextPut: (XSSimpleValue integer: index) ] ] ]
]

{ #category : 'sequences' }
XSFunctionLibrary >> insertBefore [

	<function: 'insert-before' from: 3 to: 3>
	| items index |
	items := self items: 1.
	index := (self requiredAt: 2 as: 'integer') value - 1 max: 0.
	index := index min: items size.
	^ (items first: index) , (self items: 3) , (items allButFirst: index)
]

{ #category : 'results' }
XSFunctionLibrary >> integer: anInteger [

	^ { (XSSimpleValue integer: anInteger) }
]

{ #category : 'arguments' }
XSFunctionLibrary >> items: anInteger [

	^ (call parts at: anInteger) itemsIn: focus
]

{ #category : 'strings' }
XSFunctionLibrary >> joined: aCollection with: aString [
	"The work for a long result is counted before it is made."

	focus charge: (aCollection inject: 0 into: [ :total :each | total + each size + aString size ]) // 16.
	^ self string: (aString join: aCollection)
]

{ #category : 'context' }
XSFunctionLibrary >> last [

	<function: 'last' from: 0 to: 0>
	^ self integer: focus size
]

{ #category : 'names' }
XSFunctionLibrary >> localName [

	<function: 'local-name' from: 0 to: 1>
	| node |
	node := self nodeOrCurrent: 1.
	^ self string: ((node isNil or: [ node name isNil ])
			   ifTrue: [ '' ]
			   ifFalse: [ node name localName ])
]

{ #category : 'names' }
XSFunctionLibrary >> localNameFromQName [

	<function: 'local-name-from-QName' from: 1 to: 1>
	| atom |
	atom := self atomAt: 1 as: 'QName'.
	atom ifNil: [ ^ self none ].
	^ { (XSSimpleValue type: (XSBuiltInTypes11 named: 'NCName') value: atom value localName) }
]

{ #category : 'strings' }
XSFunctionLibrary >> lowerCase [

	<function: 'lower-case' from: 1 to: 1>
	^ self string: (self stringAt: 1) asLowercase
]

{ #category : 'strings' }
XSFunctionLibrary >> matches [

	<function: 'matches' from: 2 to: 3>
	| flags pattern string |
	string := self stringAt: 1.
	pattern := (self requiredAt: 2 as: 'string') value.
	flags := (self has: 3)
		         ifTrue: [ (self requiredAt: 3 as: 'string') value ]
		         ifFalse: [ '' ].
	focus charge: string size.
	^ self boolean: ((call regexFor: pattern flags: flags) matches: string)
]

{ #category : 'x' }
XSFunctionLibrary >> max [

	<function: 'max' from: 1 to: 2>
	^ self extremeWith: 1
]

{ #category : 'totals' }
XSFunctionLibrary >> min [

	<function: 'min' from: 1 to: 2>
	^ self extremeWith: -1
]

{ #category : 'dates' }
XSFunctionLibrary >> minutesFromDateTime [

	<function: 'minutes-from-dateTime' from: 1 to: 1>
	^ self part: #minute of: 'dateTime'
]

{ #category : 'durations' }
XSFunctionLibrary >> minutesFromDuration [

	<function: 'minutes-from-duration' from: 1 to: 1>
	^ self durationPart: [ :value | self integer: ((value seconds rem: 3600) quo: 60) ]
]

{ #category : 'dates' }
XSFunctionLibrary >> minutesFromTime [

	<function: 'minutes-from-time' from: 1 to: 1>
	^ self part: #minute of: 'time'
]

{ #category : 'dates' }
XSFunctionLibrary >> monthFromDate [

	<function: 'month-from-date' from: 1 to: 1>
	^ self part: #month of: 'date'
]

{ #category : 'dates' }
XSFunctionLibrary >> monthFromDateTime [

	<function: 'month-from-dateTime' from: 1 to: 1>
	^ self part: #month of: 'dateTime'
]

{ #category : 'durations' }
XSFunctionLibrary >> monthsFromDuration [

	<function: 'months-from-duration' from: 1 to: 1>
	^ self durationPart: [ :value | self integer: (value months rem: 12) ]
]

{ #category : 'names' }
XSFunctionLibrary >> name [
	"The name as it is written, with a prefix that stands for its namespace at this place."

	<function: 'name' from: 0 to: 1>
	| node name prefix |
	node := self nodeOrCurrent: 1.
	name := node ifNotNil: [ node name ].
	name ifNil: [ ^ self string: '' ].
	prefix := node prefix.
	^ self string: (prefix isEmptyOrNil
			   ifTrue: [ name localName ]
			   ifFalse: [ prefix , ':' , name localName ])
]

{ #category : 'names' }
XSFunctionLibrary >> namespaceUri [

	<function: 'namespace-uri' from: 0 to: 1>
	| node |
	node := self nodeOrCurrent: 1.
	^ { (XSSimpleValue uri: ((node isNil or: [ node name isNil ])
			    ifTrue: [ '' ]
			    ifFalse: [ node name namespace ])) }
]

{ #category : 'names' }
XSFunctionLibrary >> namespaceUriForPrefix [

	<function: 'namespace-uri-for-prefix' from: 2 to: 2>
	| prefix element namespace |
	prefix := self stringAt: 1.
	element := self elementAt: 2.
	namespace := element context namespaceForPrefix: prefix.
	^ namespace isEmptyOrNil
		  ifTrue: [ self none ]
		  ifFalse: [ { (XSSimpleValue uri: namespace) } ]
]

{ #category : 'names' }
XSFunctionLibrary >> namespaceUriFromQName [

	<function: 'namespace-uri-from-QName' from: 1 to: 1>
	| atom |
	atom := self atomAt: 1 as: 'QName'.
	atom ifNil: [ ^ self none ].
	^ { (XSSimpleValue uri: atom value namespace) }
]

{ #category : 'conditions' }
XSFunctionLibrary >> negate [

	<function: 'not' from: 1 to: 1>
	^ self boolean: (call parts first isTrueIn: focus) not
]

{ #category : 'nodes' }
XSFunctionLibrary >> nilled [

	<function: 'nilled' from: 1 to: 1>
	| node |
	node := self nodeOrCurrent: 1.
	(node isNil or: [ node kind ~= 'element' ]) ifTrue: [ ^ self none ].
	^ self boolean: node isNilled
]

{ #category : 'names' }
XSFunctionLibrary >> nodeName [

	<function: 'node-name' from: 1 to: 1>
	| node |
	node := self nodeOrCurrent: 1.
	(node isNil or: [ node name isNil ]) ifTrue: [ ^ self none ].
	^ { (XSSimpleValue type: (XSBuiltInTypes11 named: 'QName') value: node name lexical: node name localName) }
]

{ #category : 'arguments' }
XSFunctionLibrary >> nodeOrCurrent: anInteger [
	"Answer the node, or nil for an empty argument."

	| items |
	items := (self has: anInteger)
		         ifTrue: [ self items: anInteger ]
		         ifFalse: [ { focus item } ].
	items ifEmpty: [ ^ nil ].
	(items size = 1 and: [ items first isNode ]) ifFalse: [
		XSExpressionError signal: 'XPTY0004' because: 'The function needs a node' ].
	^ items first
]

{ #category : 'results' }
XSFunctionLibrary >> none [

	^ #(  )
]

{ #category : 'strings' }
XSFunctionLibrary >> normalizeSpace [

	<function: 'normalize-space' from: 0 to: 1>
	^ self string: (XSBuiltInTypes11 token normalize: (self stringOrCurrent: 1))
]

{ #category : 'numbers' }
XSFunctionLibrary >> number [
	"What is no number becomes NaN."

	<function: 'number' from: 0 to: 1>
	| atom |
	atom := self atomOrCurrent: 1.
	atom ifNil: [ ^ { (XSSimpleValue double: Float nan) } ].
	^ { ([ (XSCaster to: XSBuiltInTypes11 double) cast: atom ]
		   on: XSExpressionError
		   do: [ XSSimpleValue double: Float nan ]) }
]

{ #category : 'arguments' }
XSFunctionLibrary >> numberAt: anInteger [

	^ self numberFrom: (self onlyAtomOf: (self atoms: anInteger))
]

{ #category : 'arguments' }
XSFunctionLibrary >> numberFrom: anAtom [

	anAtom ifNil: [ ^ nil ].
	anAtom isUntyped ifTrue: [ ^ (XSCaster to: XSBuiltInTypes11 double) cast: anAtom ].
	anAtom isNumeric ifFalse: [
		XSExpressionError
			signal: 'XPTY0004'
			because: ('The function needs a number and not a value of {1}' format: { anAtom type label }) ].
	^ anAtom
]

{ #category : 'numbers' }
XSFunctionLibrary >> numberWith: aBlock [
	"The result has the primitive type of the argument, or is an integer when the argument is one."

	| atom |
	atom := self numberAt: 1.
	atom ifNil: [ ^ self none ].
	^ { (XSSimpleValue
		   type: (atom isInteger
				    ifTrue: [ XSBuiltInTypes11 integer ]
				    ifFalse: [ XSBuiltInTypes11 named: atom primitiveName ])
		   value: (aBlock value: atom value)) }
]

{ #category : 'sequences' }
XSFunctionLibrary >> oneOrMore [

	<function: 'one-or-more' from: 1 to: 1>
	^ self checkedItems: [ :size | size >= 1 ] code: 'FORG0004'
]

{ #category : 'arguments' }
XSFunctionLibrary >> onlyAtomOf: aCollection [

	aCollection ifEmpty: [ ^ nil ].
	aCollection size = 1 ifFalse: [
		XSExpressionError signal: 'XPTY0004' because: 'The function needs one value and not several ones' ].
	^ aCollection first
]

{ #category : 'results' }
XSFunctionLibrary >> optional: anAtom [

	^ anAtom ifNil: [ self none ] ifNotNil: [ { anAtom } ]
]

{ #category : 'dates' }
XSFunctionLibrary >> part: aSelector of: aTypeName [
	"Answer a part of a date as an integer, or the seconds as a decimal."

	| atom value |
	atom := self atomAt: 1 as: aTypeName.
	atom ifNil: [ ^ self none ].
	value := atom value perform: aSelector.
	^ aSelector = #second
		  ifTrue: [ { (XSSimpleValue decimal: value) } ]
		  ifFalse: [ self integer: value ]
]

{ #category : 'sequences' }
XSFunctionLibrary >> partOf: aCollection as: aBlock [
	"The arguments 2 and 3 are the first position and the length, as doubles. Give the positions that are inside of aCollection to aBlock."

	| start end first last |
	start := self roundDouble: (self requiredAt: 2 asNumber: 'double').
	end := (self has: 3)
		       ifTrue: [ start + (self roundDouble: (self requiredAt: 3 asNumber: 'double')) ]
		       ifFalse: [ Float infinity ].
	(start isNaN or: [ end isNaN ]) ifTrue: [ ^ aBlock value: 1 value: 0 ].
	first := start <= 1
		         ifTrue: [ 1 ]
		         ifFalse: [
				         start > aCollection size
					         ifTrue: [ aCollection size + 1 ]
					         ifFalse: [ start truncated ] ].
	last := end > aCollection size
		        ifTrue: [ aCollection size ]
		        ifFalse: [
				        end <= 1
					        ifTrue: [ 0 ]
					        ifFalse: [ end truncated - 1 ] ].
	^ aBlock value: first value: (last max: first - 1)
]

{ #category : 'context' }
XSFunctionLibrary >> position [

	<function: 'position' from: 0 to: 0>
	^ self integer: focus position
]

{ #category : 'names' }
XSFunctionLibrary >> prefixFromQName [

	<function: 'prefix-from-QName' from: 1 to: 1>
	| atom |
	atom := self atomAt: 1 as: 'QName'.
	(atom isNil or: [ (atom string includes: $:) not ]) ifTrue: [ ^ self none ].
	^ { (XSSimpleValue type: (XSBuiltInTypes11 named: 'NCName') value: (atom string copyUpTo: $:)) }
]

{ #category : 'names' }
XSFunctionLibrary >> qName [

	<function: 'QName' from: 2 to: 2>
	| namespace name context prefix |
	namespace := self stringAt: 1.
	name := (self requiredAt: 2 as: 'string') value.
	prefix := (name includes: $:)
		          ifTrue: [ name copyUpTo: $: ]
		          ifFalse: [ '' ].
	(namespace isEmpty and: [ prefix isNotEmpty ]) ifTrue: [
		XSExpressionError signal: 'FOCA0002' because: 'A name without a namespace has no prefix' ].
	context := XSNamespaceContext withAll: (Dictionary new
			            at: prefix put: namespace;
			            yourself).
	^ { ((XSBuiltInTypes11 named: 'QName')
		   typedValueFrom: name
		   in: context
		   ifInvalid: [ :rule :reason | XSExpressionError signal: 'FOCA0002' because: reason ]) }
]

{ #category : 'sequences' }
XSFunctionLibrary >> remove [

	<function: 'remove' from: 2 to: 2>
	| items index |
	items := self items: 1.
	index := (self requiredAt: 2 as: 'integer') value.
	^ (index between: 1 and: items size)
		  ifTrue: [ (items first: index - 1) , (items allButFirst: index) ]
		  ifFalse: [ items ]
]

{ #category : 'arguments' }
XSFunctionLibrary >> requiredAt: anInteger as: aTypeName [

	^ (self atomAt: anInteger as: aTypeName) ifNil: [
		  XSExpressionError signal: 'XPTY0004' because: 'An argument of the function is empty' ]
]

{ #category : 'sequences' }
XSFunctionLibrary >> requiredAt: anInteger asNumber: aTypeName [
	"Answer the value of a number, changed to double."

	| atom |
	atom := (self numberAt: anInteger) ifNil: [ XSExpressionError signal: 'XPTY0004' because: 'An argument of the function is empty' ].
	^ ((XSCaster to: (XSBuiltInTypes11 named: aTypeName)) cast: atom) value
]

{ #category : 'names' }
XSFunctionLibrary >> resolveQName [
	"Read a qualified name with the namespaces at an element."

	<function: 'resolve-QName' from: 2 to: 2>
	| atom element name |
	atom := self atomAt: 1 as: 'string'.
	element := self elementAt: 2.
	atom ifNil: [ ^ self none ].
	name := (XSBuiltInTypes11 named: 'token') normalize: atom value.
	^ { ((XSBuiltInTypes11 named: 'QName')
		   typedValueFrom: name
		   in: element context
		   ifInvalid: [ :rule :reason | XSExpressionError signal: 'FONS0004' because: reason ]) }
]

{ #category : 'sequences' }
XSFunctionLibrary >> reverse [

	<function: 'reverse' from: 1 to: 1>
	^ (self items: 1) reversed
]

{ #category : 'nodes' }
XSFunctionLibrary >> root [

	<function: 'root' from: 0 to: 1>
	| node |
	node := self nodeOrCurrent: 1.
	node ifNil: [ ^ self none ].
	[ node parent isNil ] whileFalse: [ node := node parent ].
	^ { node }
]

{ #category : 'numbers' }
XSFunctionLibrary >> round [

	<function: 'round' from: 1 to: 1>
	^ self wholeNumberWith: [ :value | (value + (1 / 2)) floor ]
]

{ #category : 'numbers' }
XSFunctionLibrary >> roundDouble: aFloat [

	(aFloat isNaN or: [ aFloat isInfinite ]) ifTrue: [ ^ aFloat ].
	^ (aFloat asTrueFraction + (1 / 2)) floor asFloat
]

{ #category : 'numbers' }
XSFunctionLibrary >> roundHalfToEven [

	<function: 'round-half-to-even' from: 1 to: 2>
	| scale digits |
	digits := (self has: 2)
		          ifTrue: [ (self requiredAt: 2 as: 'integer') value ]
		          ifFalse: [ 0 ].
	digits abs > 400 ifTrue: [ XSLimitReached signalFor: 'The function round-half-to-even keeps 400 digits at most' ].
	scale := 10 raisedTo: digits.
	^ self wholeNumberWith: [ :value | (self evenFrom: value * scale) / scale ]
]

{ #category : 'dates' }
XSFunctionLibrary >> secondsFromDateTime [

	<function: 'seconds-from-dateTime' from: 1 to: 1>
	^ self part: #second of: 'dateTime'
]

{ #category : 'durations' }
XSFunctionLibrary >> secondsFromDuration [

	<function: 'seconds-from-duration' from: 1 to: 1>
	^ self durationPart: [ :value | { (XSSimpleValue decimal: (value seconds rem: 60)) } ]
]

{ #category : 'dates' }
XSFunctionLibrary >> secondsFromTime [

	<function: 'seconds-from-time' from: 1 to: 1>
	^ self part: #second of: 'time'
]

{ #category : 'private' }
XSFunctionLibrary >> setCall: aCall focus: aFocus [

	call := aCall.
	focus := aFocus
]

{ #category : 'conditions' }
XSFunctionLibrary >> signalError [

	<function: 'error' from: 0 to: 3>
	^ XSExpressionError signal: 'FOER0000' because: 'The expression calls the function error'
]

{ #category : 'strings' }
XSFunctionLibrary >> split: aBlock [
	"Find the second string in the first one. The empty string is at the begin of every string."

	| string part index |
	string := self stringAt: 1.
	part := self stringAt: 2.
	index := part ifEmpty: [ 1 ] ifNotEmpty: [ string indexOfSubCollection: part ].
	^ self string: (index = 0
			   ifTrue: [ '' ]
			   ifFalse: [ aBlock value: string value: index value: part size ])
]

{ #category : 'strings' }
XSFunctionLibrary >> startsWith [

	<function: 'starts-with' from: 2 to: 3>
	self checkCollation: 3.
	^ self boolean: ((self stringAt: 2) in: [ :part | part isEmpty or: [ (self stringAt: 1) beginsWith: part ] ])
]

{ #category : 'strings' }
XSFunctionLibrary >> string [

	<function: 'string' from: 0 to: 1>
	| items |
	items := (self has: 1)
		         ifTrue: [ self items: 1 ]
		         ifFalse: [ { focus item } ].
	items ifEmpty: [ ^ self string: '' ].
	items size = 1 ifFalse: [ XSExpressionError signal: 'XPTY0004' because: 'The function needs one value and not several ones' ].
	^ self string: (self stringOf: items first)
]

{ #category : 'results' }
XSFunctionLibrary >> string: aString [

	^ { (XSSimpleValue string: aString) }
]

{ #category : 'arguments' }
XSFunctionLibrary >> stringAt: anInteger [
	"No value counts as the empty string."

	^ (self atomAt: anInteger as: 'string') ifNil: [ '' ] ifNotNil: [ :atom | atom value ]
]

{ #category : 'strings' }
XSFunctionLibrary >> stringJoin [

	<function: 'string-join' from: 2 to: 2>
	^ self
		  joined: ((self atoms: 1) collect: [ :each | (self convert: each to: 'string') value ])
		  with: (self requiredAt: 2 as: 'string') value
]

{ #category : 'strings' }
XSFunctionLibrary >> stringLength [

	<function: 'string-length' from: 0 to: 1>
	^ self integer: (self stringOrCurrent: 1) size
]

{ #category : 'arguments' }
XSFunctionLibrary >> stringOf: anItem [

	| string |
	string := anItem string.
	focus charge: string size // 16.
	^ string
]

{ #category : 'arguments' }
XSFunctionLibrary >> stringOrCurrent: anInteger [

	(self has: anInteger) ifTrue: [ ^ self stringAt: anInteger ].
	^ self stringOf: focus item
]

{ #category : 'strings' }
XSFunctionLibrary >> stringToCodepoints [

	<function: 'string-to-codepoints' from: 1 to: 1>
	| string |
	string := self stringAt: 1.
	focus charge: string size.
	^ string collect: [ :each | XSSimpleValue integer: each asInteger ] as: Array
]

{ #category : 'sequences' }
XSFunctionLibrary >> subsequence [

	<function: 'subsequence' from: 2 to: 3>
	| items |
	items := self items: 1.
	^ self partOf: items as: [ :first :last | items copyFrom: first to: last ]
]

{ #category : 'strings' }
XSFunctionLibrary >> substring [

	<function: 'substring' from: 2 to: 3>
	| string |
	string := self stringAt: 1.
	^ self string: (self partOf: string as: [ :first :last | string copyFrom: first to: last ])
]

{ #category : 'strings' }
XSFunctionLibrary >> substringAfter [

	<function: 'substring-after' from: 2 to: 3>
	self checkCollation: 3.
	^ self split: [ :string :index :size | string allButFirst: index + size - 1 ]
]

{ #category : 'strings' }
XSFunctionLibrary >> substringBefore [

	<function: 'substring-before' from: 2 to: 3>
	self checkCollation: 3.
	^ self split: [ :string :index :size | string first: index - 1 ]
]

{ #category : 'totals' }
XSFunctionLibrary >> sum [

	<function: 'sum' from: 1 to: 2>
	| atoms |
	atoms := self totalAtoms.
	atoms ifEmpty: [
			^ (self has: 2)
				  ifTrue: [ self atoms: 2 ]
				  ifFalse: [ self integer: 0 ] ].
	^ { (self totalOf: atoms) }
]

{ #category : 'dates' }
XSFunctionLibrary >> timezoneFromDate [

	<function: 'timezone-from-date' from: 1 to: 1>
	^ self zoneOf: 'date'
]

{ #category : 'dates' }
XSFunctionLibrary >> timezoneFromDateTime [

	<function: 'timezone-from-dateTime' from: 1 to: 1>
	^ self zoneOf: 'dateTime'
]

{ #category : 'dates' }
XSFunctionLibrary >> timezoneFromTime [

	<function: 'timezone-from-time' from: 1 to: 1>
	^ self zoneOf: 'time'
]

{ #category : 'totals' }
XSFunctionLibrary >> totalAtoms [
	"A value without a type is a number here."

	^ (self atoms: 1) collect: [ :each |
			  each isUntyped
				  ifTrue: [ self numberFrom: each ]
				  ifFalse: [ each ] ]
]

{ #category : 'totals' }
XSFunctionLibrary >> totalOf: aCollection [

	| plus |
	(aCollection allSatisfy: [ :each | each isNumeric or: [ each primitiveName = 'duration' ] ]) ifFalse: [
		XSExpressionError signal: 'FORG0006' because: 'The function needs numbers or durations' ].
	plus := XSArithmeticNode left: nil operator: '+' right: nil.
	^ aCollection allButFirst inject: aCollection first into: [ :total :each |
			  focus charge: 1.
			  plus apply: total to: each ]
]

{ #category : 'strings' }
XSFunctionLibrary >> translate [
	"A character of the second string becomes the one at the same place in the third string, or goes away when that string is too short."

	<function: 'translate' from: 3 to: 3>
	| from to |
	from := (self requiredAt: 2 as: 'string') value.
	to := (self requiredAt: 3 as: 'string') value.
	^ self string: (String streamContents: [ :stream |
				   (self stringAt: 1) do: [ :each |
						   | index |
						   focus charge: 1.
						   index := from indexOf: each.
						   index = 0 ifTrue: [ stream nextPut: each ].
						   (index between: 1 and: to size) ifTrue: [ stream nextPut: (to at: index) ] ] ])
]

{ #category : 'conditions' }
XSFunctionLibrary >> trueValue [

	<function: 'true' from: 0 to: 0>
	^ self boolean: true
]

{ #category : 'sequences' }
XSFunctionLibrary >> unordered [

	<function: 'unordered' from: 1 to: 1>
	^ self items: 1
]

{ #category : 'strings' }
XSFunctionLibrary >> upperCase [

	<function: 'upper-case' from: 1 to: 1>
	^ self string: (self stringAt: 1) asUppercase
]

{ #category : 'numbers' }
XSFunctionLibrary >> wholeNumberWith: aBlock [
	"Give the exact value to aBlock. NaN, the infinite numbers and zero stay as they are."

	^ self numberWith: [ :value |
			  value isFloat
				  ifFalse: [ aBlock value: value ]
				  ifTrue: [
						  (value isNaN or: [ value isInfinite or: [ value isZero ] ])
							  ifTrue: [ value ]
							  ifFalse: [
									  | result |
									  result := (aBlock value: value asTrueFraction) asFloat.
									  (result isZero and: [ value < 0 ])
										  ifTrue: [ -0.0 ]
										  ifFalse: [ result ] ] ] ]
]

{ #category : 'dates' }
XSFunctionLibrary >> yearFromDate [

	<function: 'year-from-date' from: 1 to: 1>
	^ self part: #year of: 'date'
]

{ #category : 'dates' }
XSFunctionLibrary >> yearFromDateTime [

	<function: 'year-from-dateTime' from: 1 to: 1>
	^ self part: #year of: 'dateTime'
]

{ #category : 'durations' }
XSFunctionLibrary >> yearsFromDuration [

	<function: 'years-from-duration' from: 1 to: 1>
	^ self durationPart: [ :value | self integer: (value months quo: 12) ]
]

{ #category : 'sequences' }
XSFunctionLibrary >> zeroOrOne [

	<function: 'zero-or-one' from: 1 to: 1>
	^ self checkedItems: [ :size | size <= 1 ] code: 'FORG0003'
]

{ #category : 'dates' }
XSFunctionLibrary >> zoneOf: aTypeName [

	| atom |
	atom := self atomAt: 1 as: aTypeName.
	(atom isNil or: [ atom value offset isNil ]) ifTrue: [ ^ self none ].
	^ { (XSSimpleValue dayTimeDuration: atom value offset * 60) }
]
