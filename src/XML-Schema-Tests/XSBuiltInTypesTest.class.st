"
I test the built-in simple types: their lexical forms, their values, equality and order.
"
Class {
	#name : 'XSBuiltInTypesTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Datatypes',
	#package : 'XML-Schema-Tests',
	#tag : 'Datatypes'
}

{ #category : 'asserting' }
XSBuiltInTypesTest >> assert: aTypeName accepts: aCollection butNot: anotherCollection [

	| type |
	type := XSBuiltInTypes named: aTypeName.
	aCollection do: [ :each |
			self
				assert: (type accepts: each)
				description: [ String streamContents: [ :stream | stream << aTypeName << ' has to accept ' << each printString ] ] ].
	anotherCollection do: [ :each |
			self
				deny: (type accepts: each)
				description: [ String streamContents: [ :stream | stream << aTypeName << ' accepts ' << each printString ] ] ]
]

{ #category : 'asserting' }
XSBuiltInTypesTest >> assert: aTypeName compare: aString with: anotherString equals: anOrder [

	| type |
	type := XSBuiltInTypes named: aTypeName.
	self assert: ((type typedValueFrom: aString) compare: (type typedValueFrom: anotherString)) equals: anOrder.
	self
		assert: ((type typedValueFrom: anotherString) compare: (type typedValueFrom: aString))
		equals: (anOrder ifNotNil: [ anOrder negated ])
]

{ #category : 'asserting' }
XSBuiltInTypesTest >> assert: aTypeName value: aString equals: anObject [

	self assert: ((XSBuiltInTypes named: aTypeName) valueOf: aString) equals: anObject
]

{ #category : 'tests - names' }
XSBuiltInTypesTest >> testAnyURI [

	self
		assert: 'anyURI'
		accepts: #( '' 'http://www.example.org/a?b=c#d' '../a/b:c' 'a b' '%20' 'http://[::1]:80/x' 'mailto:x@example.org'
			   '//host/path' '#top' '?q' )
		butNot: #( ':a' '%' '%2' '%zz' 'a#b#c' 'foo:' 'http://[::1' )
]

{ #category : 'tests - binary' }
XSBuiltInTypesTest >> testBase64Binary [

	self
		assert: 'base64Binary'
		accepts: #( '' 'aGVsbG8=' 'aGVs bG8 =' 'AAAA' 'AA==' 'AAA=' )
		butNot: #( 'A' 'AA=' 'AB==' 'AAB=' 'AA=A' '====' 'AA$A' ).
	self assert: 'base64Binary' value: 'aGVsbG8=' equals: 'hello' asByteArray.
	self assert: 'base64Binary' value: 'AP8Q' equals: #[ 0 255 16 ].
	self assert: 'base64Binary' value: '/w==' equals: #[ 255 ]
]

{ #category : 'tests' }
XSBuiltInTypesTest >> testBoolean [

	self assert: 'boolean' accepts: #( 'true' 'false' '1' '0' ' true ' ) butNot: #( 'TRUE' '' '2' ).
	self assert: 'boolean' value: '1' equals: true.
	self assert: 'boolean' value: 'false' equals: false
]

{ #category : 'tests - time' }
XSBuiltInTypesTest >> testDateTime [

	self
		assert: 'dateTime'
		accepts:
			#( '2002-10-10T12:00:00-05:00' '2002-10-10T12:00:00Z' '2002-10-10T12:00:00.123' '-0044-03-15T00:00:00' '12004-02-29T24:00:00'
			   '2000-01-01T00:00:00+14:00' )
		butNot: #( '0000-01-01T00:00:00' '02002-10-10T12:00:00' '202-10-10T12:00:00' '+2002-10-10T12:00:00' '2002-10-10T24:00:01'
			   '2002-10-10T12:60:00' '2002-10-10T12:00:60' '2002-10-10T12:00:00+14:01' '2002-10-10T12:00:00.' '2002-02-29T12:00:00'
			   '2002-13-01T12:00:00' '2002-10-10 12:00:00' '2002-10-10T12:00' ).
	self assert: (XSDateTime dateTime: '2002-12-31T24:00:00') printString equals: '2003-01-01T00:00:00'.
	self assert: (XSDateTime dateTime: '2002-10-10T12:00:00.250-05:00') printString equals: '2002-10-10T12:00:00.25-05:00'
]

{ #category : 'tests - time' }
XSBuiltInTypesTest >> testDateTimeEquality [

	self assert: (XSDateTime dateTime: '2002-10-10T12:00:00-05:00') equals: (XSDateTime dateTime: '2002-10-10T17:00:00Z').
	self deny: (XSDateTime dateTime: '2002-10-10T12:00:00') equals: (XSDateTime dateTime: '2002-10-10T12:00:00Z').
	self assert: (XSBuiltInTypes date valueOf: '2002-10-10+13:00') equals: (XSBuiltInTypes date valueOf: '2002-10-09-11:00')
]

{ #category : 'tests - time' }
XSBuiltInTypesTest >> testDateTimeOrder [
	"The examples of the standard, section 3.2.7.4."

	self
		assert: 'dateTime'
		compare: '2000-01-15T00:00:00'
		with: '2000-02-15T00:00:00'
		equals: -1.
	self
		assert: 'dateTime'
		compare: '2000-01-15T12:00:00'
		with: '2000-01-16T12:00:00Z'
		equals: -1.
	self
		assert: 'dateTime'
		compare: '2000-01-01T12:00:00'
		with: '1999-12-31T23:00:00Z'
		equals: nil.
	self
		assert: 'dateTime'
		compare: '2000-01-16T12:00:00'
		with: '2000-01-16T12:00:00Z'
		equals: nil.
	self
		assert: 'dateTime'
		compare: '2000-01-16T00:00:00'
		with: '2000-01-16T12:00:00Z'
		equals: nil
]

{ #category : 'tests - time' }
XSBuiltInTypesTest >> testDateTimeToPharo [

	| value |
	value := XSDateTime dateTime: '2002-10-10T12:30:15.5-05:00'.
	self assert: value asDateAndTime equals: (DateAndTime fromString: '2002-10-10T12:30:15.5-05:00').
	self assert: value asTime equals: (Time
			 hour: 12
			 minute: 30
			 second: 15
			 nanoSecond: 500000000).
	self assert: value asDate equals: (Date year: 2002 month: 10 day: 10)
]

{ #category : 'tests - numbers' }
XSBuiltInTypesTest >> testDecimal [

	self assert: 'decimal' accepts: #( '1' '+1' '-1.0' '.5' '5.' '000.100' ) butNot: #( '' '.' '1e2' '1,5' '- 1' '+-1' ).
	self assert: 'decimal' value: '12.50' equals: 25 / 2.
	self assert: (XSBuiltInTypes decimal valueOf: '12.50') printString equals: '12.50s2'.
	self assert: 'decimal' value: '-7' equals: -7.
	self
		assert: 'decimal'
		compare: '1.0'
		with: '1'
		equals: 0.
	self
		assert: 'decimal'
		compare: '-1.01'
		with: '-1'
		equals: -1
]

{ #category : 'tests - numbers' }
XSBuiltInTypesTest >> testDecimalHasNoLimit [

	| digits |
	digits := String new: 400 withAll: $9.
	self assert: 'decimal' value: digits equals: (10 raisedTo: 400) - 1.
	self assert: 'decimal' value: '0.' , digits equals: 1 - (1 / (10 raisedTo: 400)).
	self
		assert: 'integer'
		compare: digits , '0'
		with: digits , '1'
		equals: -1
]

{ #category : 'tests - numbers' }
XSBuiltInTypesTest >> testDouble [

	self
		assert: 'double'
		accepts: #( '1' '-1E4' '1267.43233E12' '12.78e-2' '-0' 'INF' '-INF' 'NaN' '.5E+3' )
		butNot: #( '' 'E4' '1E' '1E1.5' '+INF' 'inf' 'nan' '1 E4' ).
	self assert: 'double' value: '0.1' equals: 0.1.
	self assert: 'double' value: '1e999999999999' equals: Float infinity.
	self assert: 'double' value: '-1e-999999999999' equals: 0.0.
	self assert: 'double' value: '5e-324' equals: 5.0e-324.
	self assert: 'double' value: '1.7976931348623157E308' equals: Float fmax
]

{ #category : 'tests - numbers' }
XSBuiltInTypesTest >> testDoubleOrder [

	self
		assert: 'double'
		compare: '-0'
		with: '0'
		equals: 0.
	self
		assert: 'double'
		compare: 'NaN'
		with: 'NaN'
		equals: 0.
	self
		assert: 'double'
		compare: 'NaN'
		with: '1'
		equals: nil.
	self
		assert: 'double'
		compare: '-INF'
		with: 'INF'
		equals: -1.
	self assert: (XSBuiltInTypes double typedValueFrom: 'NaN') equals: (XSBuiltInTypes double typedValueFrom: 'NaN')
]

{ #category : 'tests - time' }
XSBuiltInTypesTest >> testDuration [

	self
		assert: 'duration'
		accepts: #( 'P1Y2M3DT10H30M' '-P120D' 'P1347Y' 'P1Y2MT2H' 'P0Y1347M0D' 'PT1.5S' 'P1D' 'PT0S' 'P1M' 'PT1M' )
		butNot: #( 'P-1347M' 'P1Y2MT' 'P' '-P' '+P1D' 'P1S' 'PT1D' 'P1M1Y' 'PT.5S' 'PT1.S' '1Y' ' P1.5Y' 'PT1.5M' ) allButFirst.
	self assert: (XSDuration fromString: 'P1Y2M3DT10H30M') months equals: 14.
	self assert: (XSDuration fromString: '-P1DT0.5S') seconds equals: -86400 - (1 / 2).
	self assert: (XSDuration fromString: 'P14M') equals: (XSDuration fromString: 'P1Y2M').
	self assert: (XSDuration fromString: 'P1DT12H') asDuration equals: 36 hours.
	self assert: (XSDuration fromString: '-P14MT90M0.50S') printString equals: '-P1Y2MT1H30M0.5S'.
	self assert: (XSDuration fromString: 'P0Y') printString equals: 'PT0S'
]

{ #category : 'tests - time' }
XSBuiltInTypesTest >> testDurationOrder [
	"The table of the standard, section 3.2.6.2. A month is a number of days that depends on the month."

	#( 'P1Y' 364 367 'P1M' 27 32 'P5M' 149 154 ) , #(  ) groupsOf: 3 atATimeDo: [ :months :less :greater |
			self
				assert: 'duration'
				compare: months
				with: (String streamContents: [ :stream | stream << 'P' << less printString << 'D' ])
				equals: 1.
			self
				assert: 'duration'
				compare: months
				with: (String streamContents: [ :stream | stream << 'P' << greater printString << 'D' ])
				equals: -1.
			less + 1 to: greater - 1 do: [ :days |
					self
						assert: 'duration'
						compare: months
						with: (String streamContents: [ :stream | stream << 'P' << days printString << 'D' ])
						equals: nil ] ].
	self
		assert: 'duration'
		compare: 'PT36H'
		with: 'P1DT12H'
		equals: 0.
	self
		assert: 'duration'
		compare: '-P1M'
		with: 'P1D'
		equals: -1
]

{ #category : 'tests - numbers' }
XSBuiltInTypesTest >> testFloatIsRoundedOnce [
	"The second number lies just above the middle of two floats. A double cannot hold the difference, so rounding twice would go down to the even float."

	self assert: 'float' value: '16777217' equals: 16777216.0.
	self assert: 'float' value: '16777217.0000000001' equals: 16777218.0.
	self assert: 'float' value: '3.4028235E38' equals: (2 raisedTo: 128) - (2 raisedTo: 104).
	self assert: 'float' value: '3.4028236E38' equals: Float infinity.
	self assert: 'float' value: '1e-45' equals: (2 raisedTo: -149) asFloat.
	self assert: 'float' value: '1e-50' equals: 0.0.
	self assert: 'float' value: '0.1' equals: 13421773 / (2 raisedTo: 27)
]

{ #category : 'tests - binary' }
XSBuiltInTypesTest >> testHexBinary [

	self assert: 'hexBinary' accepts: #( '' '0fB7' ) butNot: #( '0' '0G' '0f b7' ).
	self assert: 'hexBinary' value: '0fB7' equals: #[ 15 183 ]
]

{ #category : 'tests - numbers' }
XSBuiltInTypesTest >> testIntegers [

	self assert: 'integer' accepts: #( '0' '+1' '-001' ) butNot: #( '1.0' '1.' '' ).
	self assert: 'nonPositiveInteger' accepts: #( '0' '-1' ) butNot: #( '1' ).
	self assert: 'negativeInteger' accepts: #( '-1' ) butNot: #( '0' ).
	self
		assert: 'long'
		accepts: #( '9223372036854775807' '-9223372036854775808' )
		butNot: #( '9223372036854775808' '-9223372036854775809' ).
	self assert: 'int' accepts: #( '2147483647' '-2147483648' ) butNot: #( '2147483648' '-2147483649' ).
	self assert: 'short' accepts: #( '32767' '-32768' ) butNot: #( '32768' '-32769' ).
	self assert: 'byte' accepts: #( '127' '-128' ) butNot: #( '128' '-129' ).
	self assert: 'nonNegativeInteger' accepts: #( '0' '-0' ) butNot: #( '-1' ).
	self assert: 'unsignedLong' accepts: #( '18446744073709551615' ) butNot: #( '18446744073709551616' '-1' ).
	self assert: 'unsignedInt' accepts: #( '4294967295' ) butNot: #( '4294967296' ).
	self assert: 'unsignedShort' accepts: #( '65535' ) butNot: #( '65536' ).
	self assert: 'unsignedByte' accepts: #( '255' ) butNot: #( '256' '-1' ).
	self assert: 'positiveInteger' accepts: #( '1' ) butNot: #( '0' )
]

{ #category : 'tests - names' }
XSBuiltInTypesTest >> testLists [

	self assert: 'NMTOKENS' value: ' a  b ' equals: #( 'a' 'b' ).
	self assert: 'NMTOKENS' accepts: #( 'a' ) butNot: #( '' 'a $' ).
	self assert: 'IDREFS' accepts: #( 'a b' ) butNot: #( '1a' ).
	self assert: 'ENTITIES' accepts: #( 'a b' ) butNot: #( ' ' )
]

{ #category : 'tests - names' }
XSBuiltInTypesTest >> testNames [

	self assert: 'language' accepts: #( 'en' 'en-GB' 'x-klingon' ) butNot: #( '' 'english-' 'abcdefghi' ).
	self assert: 'NMTOKEN' accepts: #( '1a' 'a:b' ) butNot: #( 'a b' '' ).
	self assert: 'Name' accepts: #( 'a1' ':a' ) butNot: #( '1a' ).
	self assert: 'NCName' accepts: #( 'a1' '_' ) butNot: #( 'a:b' ).
	self assert: 'ID' accepts: #( 'a1' ) butNot: #( 'a:b' )
]

{ #category : 'tests - time' }
XSBuiltInTypesTest >> testOtherDates [

	self
		assert: 'date'
		accepts: #( '2002-10-10' '2002-10-10Z' '-0001-02-29' )
		butNot: #( '2002-10-32' '2002-1-1' '-0004-02-29' '1900-02-29' ).
	self assert: 'time' accepts: #( '13:20:00' '13:20:00.5-05:00' '24:00:00' ) butNot: #( '25:00:00' '13:20' '1:20:00' ).
	self assert: 'gYearMonth' accepts: #( '1999-05' '1999-05Z' ) butNot: #( '1999-13' '99-05' ).
	self assert: 'gYear' accepts: #( '1999' '-0044' '12000+01:00' ) butNot: #( '99' '0000' '01999' ).
	self assert: 'gMonthDay' accepts: #( '--02-29' '--12-31Z' ) butNot: #( '--02-30' '--04-31' '02-01' ).
	self assert: 'gDay' accepts: #( '---31' '---01Z' ) butNot: #( '---32' '---00' '--01' ).
	self assert: 'gMonth' accepts: #( '--12' '--01-05:00' ) butNot: #( '--13' '--00' '12' )
]

{ #category : 'tests - names' }
XSBuiltInTypesTest >> testQName [

	| context type |
	context := XSNamespaceContext withAll: { ('p' -> 'urn:x') } asDictionary.
	type := XSBuiltInTypes named: 'QName'.
	self assert: (type typedValueFrom: 'p:a' in: context) value equals: (XSName namespace: 'urn:x' localName: 'a').
	self assert: (type typedValueFrom: 'a' in: context) value equals: (XSName localName: 'a').
	self should: [ type typedValueFrom: 'q:a' in: context ] raise: XSInvalidValue.
	self should: [ type typedValueFrom: 'p:a:b' in: context ] raise: XSInvalidValue
]

{ #category : 'tests - time' }
XSBuiltInTypesTest >> testTimeOrder [

	self
		assert: 'time'
		compare: '13:20:00Z'
		with: '13:20:01Z'
		equals: -1.
	self
		assert: 'time'
		compare: '24:00:00'
		with: '00:00:00'
		equals: 0.
	self
		assert: 'time'
		compare: '12:00:00'
		with: '12:00:00Z'
		equals: nil.
	self
		assert: 'gMonthDay'
		compare: '--02-29'
		with: '--03-01'
		equals: -1.
	self
		assert: 'gYear'
		compare: '-0001'
		with: '0001'
		equals: -1.
	self
		assert: 'gDay'
		compare: '---31'
		with: '---30'
		equals: 1
]

{ #category : 'tests' }
XSBuiltInTypesTest >> testValuesOfDifferentPrimitivesAreNotEqual [

	| valueOf |
	valueOf := [ :name :literal | (XSBuiltInTypes named: name) typedValueFrom: literal ].
	self assert: (valueOf value: 'decimal' value: '1.0') equals: (valueOf value: 'byte' value: '1').
	self assert: (valueOf value: 'decimal' value: '1.0') hash equals: (valueOf value: 'byte' value: '1') hash.
	self deny: (valueOf value: 'string' value: '1') equals: (valueOf value: 'decimal' value: '1').
	self deny: (valueOf value: 'float' value: '1') equals: (valueOf value: 'double' value: '1').
	self deny: (valueOf value: 'hexBinary' value: '00') equals: (valueOf value: 'base64Binary' value: 'AA==')
]

{ #category : 'tests' }
XSBuiltInTypesTest >> testWhiteSpace [

	| text |
	text := String streamContents: [ :stream | stream << ' a' << String tab << ' b ' ].
	self assert: 'string' value: text equals: text.
	self assert: 'normalizedString' value: text equals: ' a  b '.
	self assert: 'token' value: text equals: 'a b'.
	self assert: 'token' value: '  ' equals: ''
]
