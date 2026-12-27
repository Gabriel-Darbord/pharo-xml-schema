"
I am one of the date and time types of XML Schema 1.1. My values can have the year 0, see XSDateTime11.
"
Class {
	#name : 'XSDateTimePrimitive11',
	#superclass : 'XSDateTimePrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'private' }
XSDateTimePrimitive11 >> valueClass [

	^ XSDateTime11
]

{ #category : 'private' }
XSDateTimePrimitive11 >> yearFrom: aScanner [

	^ aScanner yearWithZero
]
