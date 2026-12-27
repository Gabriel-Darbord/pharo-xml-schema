"
I am a regular expression of XML Schema 1.1. See XSRegexParser11 for the differences.
	(XSRegex11 on: '[a-z-9]+') matches: 'a-9'. ""true""
"
Class {
	#name : 'XSRegex11',
	#superclass : 'XSRegex',
	#category : 'XML-Schema-Regex',
	#package : 'XML-Schema',
	#tag : 'Regex'
}

{ #category : 'accessing' }
XSRegex11 class >> parserClass [

	^ XSRegexParser11
]
