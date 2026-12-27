"
I test the XPath expressions of assertions and type alternatives: syntax, values, functions, and what is not supported.
"
Class {
	#name : 'XSExpressionTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Expressions',
	#package : 'XML-Schema-Tests',
	#tag : 'Expressions'
}

{ #category : 'running' }
XSExpressionTest >> codeOf: aString [
	"Answer the code of the error that an expression has."

	[ self valuesOf: aString ]
		on: XSExpressionProblem
		do: [ :problem | ^ problem code ].
	^ nil
]

{ #category : 'running' }
XSExpressionTest >> context [

	^ XSNamespaceContext withAll: (Dictionary with: 'xs' -> 'http://www.w3.org/2001/XMLSchema')
]

{ #category : 'running' }
XSExpressionTest >> does: anExpression match: aString to: aPattern [

	^ anExpression isTrueAt: nil variables: (Dictionary newFromPairs: {
				   'string'.
				   { (XSSimpleValue untyped: aString) }.
				   'pattern'.
				   { (XSSimpleValue untyped: aPattern) } })
]

{ #category : 'running' }
XSExpressionTest >> elementNamed: aString order: anInteger [

	^ XSDataElement new
		  name: (XSName localName: aString);
		  context: XSNamespaceContext new;
		  order: anInteger;
		  yourself
]

{ #category : 'running' }
XSExpressionTest >> is: aString [
	"Answer whether an expression is true."

	^ (self valuesOf: aString) = #( 'true' )
]

{ #category : 'running' }
XSExpressionTest >> itemWith: aString price: anotherString order: anInteger [

	^ (self elementNamed: 'item' order: anInteger)
		  attributes: { ((XSDataAttribute
				    name: (XSName localName: 'price')
				    string: anotherString
				    value: (XSBuiltInTypes11 decimal typedValueFrom: anotherString))
				   order: anInteger + 1;
				   yourself) };
		  addChild: (XSDataText new
				   string: aString;
				   order: anInteger + 2;
				   yourself);
		  value: (XSBuiltInTypes11 string typedValueFrom: aString);
		  yourself
]

{ #category : 'tests - problems' }
XSExpressionTest >> testAlternativeProfile [
	"These are the conditions that every processor has to know for type alternatives."

	#( '@a = 1' '@a' 'not(@a = ''x'') and (@b < 2 or @c)' '@a cast as xs:int = 1' 'xs:date(@a) > xs:date(''2026-01-01'')'
	   '''a'' = @p:a' ) do: [ :each |
		self assert: (XSExpression on: each in: (self context extendedWith: (Dictionary with: 'p' -> 'urn:p'))) isInAlternativeProfile ].
	#( '@a + 1 = 2' 'count(@*) = 1' 'item' '@a = (1, 2)' 'starts-with(@a, ''x'')' ) do: [ :each |
		self deny: (XSExpression on: each in: self context) isInAlternativeProfile ]
]

{ #category : 'tests - values' }
XSExpressionTest >> testArithmetic [

	self assert: (self valuesOf: '2 + 3 * 4') equals: #( '14' ).
	self assert: (self valuesOf: '7 idiv 2, -7 mod 3, 7 div 2') equals: #( '3' '-1' '3.5' ).
	self assert: (self valuesOf: '- 2 + 3, --2, 3 - 2 - 1') equals: #( '1' '2' '0' ).
	self assert: (self valuesOf: '0.1 + 0.2, 1e0 div 0') equals: #( '0.3' 'INF' ).
	self assertEmpty: (self valuesOf: '1 + ()').
	self assert: (self codeOf: '1 div 0') equals: 'FOAR0001'.
	self assert: (self codeOf: '1 + ''a''') equals: 'XPTY0004'
]

{ #category : 'tests - values' }
XSExpressionTest >> testArithmeticOfDates [

	self assert: (self valuesOf: 'xs:date(''2004-02-29'') + xs:yearMonthDuration(''P1Y'')') equals: #( '2005-02-28' ).
	self assert: (self valuesOf: 'xs:date(''2004-03-01'') - xs:date(''2004-02-01'')') equals: #( 'P29D' ).
	self
		assert: (self valuesOf: 'xs:dateTime(''2004-02-28T23:00:00Z'') + xs:dayTimeDuration(''PT2H'')')
		equals: #( '2004-02-29T01:00:00Z' ).
	self assert: (self valuesOf: 'xs:dayTimeDuration(''PT2H'') * 1.5') equals: #( 'PT3H' )
]

{ #category : 'tests - problems' }
XSExpressionTest >> testEveryFunctionIsKnown [
	"A name is supported, or it is known and unsupported, but never both."

	| library |
	library := XSFunctionLibrary.
	self assertEmpty: (library supportedNames intersection: library unsupportedNames).
	self assert: library supportedNames size > 80
]

{ #category : 'tests - problems' }
XSExpressionTest >> testFailuresAreToldApart [
	"False and an error are the same for an assertion. A limit is something else."

	| rules |
	rules := #( '1 = 1' '1 = 2' '1 div 0' 'count(1 to 1000000000) > 1' ) collect: [ :each |
			         | result |
			         result := 'true'.
			         (XSExpression on: each in: self context)
				         testAt: nil
				         variables: Dictionary new
				         ifFailed: [ :rule :reason | result := rule ].
			         result ].
	self assert: rules equals: { 'true'. nil. nil. 'resource-limit' }
]

{ #category : 'tests - problems' }
XSExpressionTest >> testFlagsOfMatches [
	"The flags are looked at in each call, also when the pattern is known already."

	| expression rules |
	expression := XSExpression on: 'matches("ABC", "abc", $flags)' in: self context variables: #( 'flags' ).
	rules := #( 'i' '' 'i' 'zz' '' ) collect: [ :each |
			         | result |
			         result := 'true'.
			         expression
				         testAt: nil
				         variables: (Dictionary with: 'flags' -> { (XSSimpleValue untyped: each) })
				         ifFailed: [ :rule :reason |
						         result := rule ifNil: [
								                   (reason includesSubstring: 'FORX0001')
									                   ifTrue: [ 'wrong' ]
									                   ifFalse: [ 'false' ] ] ].
			         result ].
	self assert: rules equals: #( 'unsupported' 'false' 'unsupported' 'wrong' 'false' ).
	self should: [ XSExpression on: 'matches(@a, @b, "i")' in: self context ] raise: XSUnsupportedExpression
]

{ #category : 'tests - values' }
XSExpressionTest >> testFunctions [

	self assert: (self valuesOf: 'substring(''12345'', 1.5, 2.6), upper-case(''abc'')') equals: #( '234' 'ABC' ).
	self assert: (self valuesOf: 'sum((1, 2.5)), avg((1, 2)), max((1, 2.5))') equals: #( '3.5' '1.5' '2.5' ).
	self assert: (self valuesOf: 'string-join((''a'', ''b''), ''-''), concat(''a'', 1, ())') equals: #( 'a-b' 'a1' ).
	self assert: (self valuesOf: 'year-from-date(xs:date(''2004-02-28'')), round(-2.5)') equals: #( '2004' '-2' ).
	self assert: (self is: 'matches(''abracadabra'', ''^a.*a$'') and not(matches(''abracadabra'', ''^bra''))')
]

{ #category : 'tests - values' }
XSExpressionTest >> testGeneralComparison [
	"A general comparison looks for one pair, and an empty sequence has none."

	self assert: (self is: '(1, 2, 3) = (3, 4)').
	self assert: (self is: '(1, 2) != (1, 2)').
	self deny: (self is: '() = 1').
	self deny: (self is: 'not(() != 1) and () = ()').
	self assert: (self codeOf: '''a'' < 1') equals: 'XPTY0004'
]

{ #category : 'tests - problems' }
XSExpressionTest >> testInvalidExpressions [

	#( '1 +' '(1, 2' '1a' '$x' 'foo()' 'count()' 'count(1, 2)' 'a:b' '1 cast as xs:nothing' 'if (1) then 2' '1 < 2 < 3' '' '[1]'
	   'bar::a' ) do: [ :each | self should: [ XSExpression on: each in: self context ] raise: XSInvalidExpression ]
]

{ #category : 'tests - problems' }
XSExpressionTest >> testLimits [
	"The work of an expression and its nesting are bounded."

	self should: [ self valuesOf: 'count(1 to 1000000000)' ] raise: XSLimitReached.
	self should: [ self valuesOf: 'count(for $x in 1 to 10000, $y in 1 to 10000 return $x)' ] raise: XSLimitReached.
	self should: [ self valuesOf: (String new: 500 withAll: $() , '1' , (String new: 500 withAll: $)) ] raise: XSLimitReached
]

{ #category : 'tests - values' }
XSExpressionTest >> testLogic [

	self assert: (self is: 'true() or 1 div 0').
	self assert: (self is: 'not(())').
	self assert: (self is: 'if (()) then false() else true()').
	self assert: (self is: 'boolean(''a'') and not(boolean(''''))')
]

{ #category : 'tests - problems' }
XSExpressionTest >> testMatchesInSeveralProcesses [
	"The call keeps its last pattern. A process that interrupts another one must not give it the wrong pattern."

	| expression failures stop fast |
	expression := XSExpression on: 'matches($string, $pattern)' in: self context variables: #( 'string' 'pattern' ).
	failures := 0.
	stop := false.
	fast := [
		        [ stop ] whileFalse: [
				        (self does: expression match: 'yyy' to: '^y+$') ifFalse: [ failures := failures + 1 ].
				        (Delay forMilliseconds: 1) wait ] ] forkAt: Processor activePriority + 1.
	[ 20000 timesRepeat: [ (self does: expression match: 'xxx' to: '^x+$') ifFalse: [ failures := failures + 1 ] ] ] ensure: [
		stop := true ].
	fast terminate.
	self assert: failures equals: 0
]

{ #category : 'tests - trees' }
XSExpressionTest >> testNeedsContent [
	"Only an expression that looks inside of the element needs its tree. Self and parent lead to the element, and its value is its content."

	#( '@a = 1' '@a < @b' '$value > 3' 'exists(@a) or empty(@b)' 'every $x in $value satisfies $x > 0'
	   './@a = 1' 'self::a/@b = 1' '@a/../@b' 'self::a[@b]/@c' 'name(self::a)' 'name(.)' 'resolve-QName(@a, .)' ) do: [ :each |
		self deny: (XSExpression on: each in: self context variables: #( 'value' )) needsContent description: each ].
	#( 'item' '. = 1' 'string()' 'count(*) > 1' '@a = item/@b' './/a' 'self::a = 1' 'self::node() = 1' '@a/.. = 1' 'contains(self::a, "x")'
	   '(self::a)[1] = 1' 'self::a[. = 1]/@b' './self::a = 1' 'self::a/b' 'resolve-QName(., .)' 'self::a/string()' 'root(@a) = 1'
	   'string(root(@a))' 'root(@a)/b' 'root()' 'root(self::a) = 1' ) do: [ :each |
		self assert: (XSExpression on: each in: self context variables: #( 'value' )) needsContent description: each ]
]

{ #category : 'tests - trees' }
XSExpressionTest >> testNodesComeOnceInTheirOrder [

	self assert: (self valuesOf: '(item[2] | item[1] | item)/@price' at: self tree) equals: #( '3' '4.5' ).
	self assert: (self valuesOf: 'item[1] << item[2], item[1] is item[1]' at: self tree) equals: #( 'true' 'true' ).
	self assert: (self valuesOf: 'count(* except note), count(* intersect note)' at: self tree) equals: #( '2' '1' )
]

{ #category : 'tests - trees' }
XSExpressionTest >> testNothingAboveTheElement [
	"An assertion cannot see the elements around its own."

	self assertEmpty: (self valuesOf: '..' at: self tree).
	self assertEmpty: (self valuesOf: 'ancestor::*' at: self tree)
]

{ #category : 'tests - trees' }
XSExpressionTest >> testPaths [

	self assert: (self valuesOf: 'item' at: self tree) equals: #( 'pen' 'ink' ).
	self assert: (self valuesOf: 'item/@price' at: self tree) equals: #( '3' '4.5' ).
	self assert: (self valuesOf: 'item[@price > 3]/text()' at: self tree) equals: #( 'ink' ).
	self assert: (self valuesOf: 'item[2]/preceding-sibling::*, count(.//node())' at: self tree) equals: #( 'pen' '5' ).
	self assert: (self valuesOf: 'sum(item/@price) = 7.5' at: self tree) equals: #( 'true' )
]

{ #category : 'tests - values' }
XSExpressionTest >> testQuantifiersAndLoops [

	self assert: (self is: 'some $x in (1, 2) satisfies $x = 2').
	self deny: (self is: 'every $x in (1, 2) satisfies $x = 2').
	self assert: (self is: 'every $x in () satisfies false()').
	self assert: (self valuesOf: 'for $x in 1 to 2, $y in $x to 3 return $x * $y') equals: #( '1' '2' '3' '4' '6' )
]

{ #category : 'tests - values' }
XSExpressionTest >> testSequences [

	self assert: (self valuesOf: '(1 to 6)[. mod 2 = 0]') equals: #( '2' '4' '6' ).
	self assert: (self valuesOf: '(5, 6, 7)[last()], (5, 6, 7)[position() < 3]') equals: #( '7' '5' '6' ).
	self assert: (self valuesOf: 'subsequence(1 to 5, 2, 3), reverse(1 to 3)') equals: #( '2' '3' '4' '3' '2' '1' ).
	self assert: (self valuesOf: 'count(distinct-values((1, 1.0, ''a'', ''a'')))') equals: #( '2' )
]

{ #category : 'tests - trees' }
XSExpressionTest >> testTypedValues [
	"The attribute is a date, so it compares with a date. A string cannot do this."

	self assert: (self valuesOf: '@day < xs:date(''2026-02-01'')' at: self tree) equals: #( 'true' ).
	self assert: (self valuesOf: 'data(@day) instance of xs:date' at: self tree) equals: #( 'true' ).
	self should: [ self valuesOf: '@day < ''2026-02-01''' at: self tree ] raise: XSExpressionError
]

{ #category : 'tests - values' }
XSExpressionTest >> testTypes [

	self assert: (self is: '5 instance of xs:decimal and not(5.0 instance of xs:integer)').
	self assert: (self is: 'xs:int(5) instance of xs:long').
	self assert: (self is: '''5'' castable as xs:integer and not(''x'' castable as xs:integer)').
	self assert: (self valuesOf: '1.7 cast as xs:integer, xs:double(''1e10'')') equals: #( '1' '1.0E10' ).
	self assert: (self codeOf: '() cast as xs:integer') equals: 'XPTY0004'.
	self assert: (self codeOf: '5 treat as xs:string') equals: 'XPDY0050'
]

{ #category : 'tests - problems' }
XSExpressionTest >> testUnsupportedExpressions [
	"Each of them is correct. So the answer is not that it is wrong, and it is no value either."

	#( 'replace(''a'', ''b'', ''c'')' 'tokenize(''a b'', '' '')' 'deep-equal(1, 1)' 'normalize-unicode(''a'')' ) do: [ :each |
		self should: [ XSExpression on: each in: self context ] raise: XSUnsupportedExpression ]
]

{ #category : 'tests - values' }
XSExpressionTest >> testValueComparison [

	self assert: (self is: '1 eq 1.0').
	self assertEmpty: (self valuesOf: '1 eq ()').
	self assert: (self is: 'xs:date(''2004-01-01'') lt xs:date(''2004-01-02'')').
	self assert: (self codeOf: '(1, 2) eq 1') equals: 'XPTY0004'
]

{ #category : 'running' }
XSExpressionTest >> tree [
	"Answer the root of a small tree: <order day='2026-01-05'><item price='3'>pen</item><item price='4.5'>ink</item><note/></order>."

	| root |
	root := (self elementNamed: 'order' order: 1)
		        attributes: { ((XSDataAttribute
				          name: (XSName localName: 'day')
				          string: '2026-01-05'
				          value: (XSBuiltInTypes11 date typedValueFrom: '2026-01-05'))
				         order: 2;
				         yourself) };
		        yourself.
	root content: 'element-only'.
	root addChild: (self itemWith: 'pen' price: '3' order: 3).
	root addChild: (self itemWith: 'ink' price: '4.5' order: 6).
	root addChild: ((self elementNamed: 'note' order: 9)
			 content: 'empty';
			 yourself).
	^ root
]

{ #category : 'running' }
XSExpressionTest >> valuesOf: aString [
	"Answer the items of an expression as strings. The prefix xs is known."

	^ (XSExpression value: aString in: self context) collect: [ :each | each string ] as: Array
]

{ #category : 'running' }
XSExpressionTest >> valuesOf: aString at: aNode [

	^ ((XSExpression on: aString in: self context) itemsAt: aNode variables: Dictionary new)
		  collect: [ :each | each string ]
		  as: Array
]
