"
An expression asks for the value, the type or the attributes of a node, but a check of them came to no end: it reached a limit, or it needs something that this library does not support. So nobody knows the result of the expression either, and it counts neither as true nor as false.

My open rule is the one of that check.

| schema |
schema := XSSchema fromString: '<xs:schema xmlns:xs=""http://www.w3.org/2001/XMLSchema"">
	<xs:simpleType name=""slow""><xs:restriction base=""xs:int""><xs:assertion test=""count(1 to 5000000) gt $value""/></xs:restriction></xs:simpleType>
	<xs:element name=""r""><xs:complexType><xs:attribute name=""a"" type=""slow""/><xs:assert test=""@a lt 5""/></xs:complexType></xs:element>
</xs:schema>' version: '1.1'.
(schema validate: '<r a=""9""/>') outcome
"
Class {
	#name : 'XSUnknownValue',
	#superclass : 'XSExpressionProblem',
	#instVars : [
		'openRule'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'signaling' }
XSUnknownValue class >> signalFor: aNode part: aPart rule: aString [
	"aPart is what the expression asks for: the value, the type or the attributes."

	^ self new
		  openRule: aString;
		  signal: (String streamContents: [ :stream |
						   stream << 'Nobody knows the ' << aPart << ' of '.
						   aNode name ifNil: [ stream << 'a text' ] ifNotNil: [ :found | stream << aNode kind << ' ' << found printString ].
						   stream << ', because a check of it came to no end' ])
]

{ #category : 'signaling' }
XSUnknownValue class >> signalFor: aNode rule: aString [

	^ self signalFor: aNode part: 'value' rule: aString
]

{ #category : 'accessing' }
XSUnknownValue >> openRule [

	^ openRule
]

{ #category : 'accessing' }
XSUnknownValue >> openRule: aString [

	openRule := aString
]
