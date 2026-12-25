"
I test how schema documents are read, put together and refused. The documents are held in memory, see XSMemoryLocator.
"
Class {
	#name : 'XSSchemaTest',
	#superclass : 'TestCase',
	#instVars : [
		'files'
	],
	#category : 'XML-Schema-Tests-Reading',
	#package : 'XML-Schema-Tests',
	#tag : 'Reading'
}

{ #category : 'helpers' }
XSSchemaTest >> file: aName namespace: aNamespace containing: aString [
	"Keep a schema document whose target namespace has the prefix t."

	| target |
	target := aNamespace ifEmpty: [ '' ] ifNotEmpty: [ 'targetNamespace="{1}" xmlns:t="{1}"' format: { aNamespace } ].
	files
		at: 'http://example.org/' , aName
		put: ('<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" {1}>{2}</xs:schema>' format: {
					 target.
					 aString })
]

{ #category : 'helpers' }
XSSchemaTest >> read: aName [

	^ XSSchemaLoader new
		  locator: files;
		  loadAt: 'http://example.org/' , aName;
		  schema
]

{ #category : 'helpers' }
XSSchemaTest >> refuse: aString for: aRule [
	"The schema with aString in it has to break aRule, and nothing else."

	self
		should: [ self schemaWith: aString ]
		raise: XSInvalidSchema
		withExceptionDo: [ :error | self assert: (error problems collect: [ :each | each rule ] as: Set) asArray equals: { aRule } ]
]

{ #category : 'helpers' }
XSSchemaTest >> schemaWith: aString [

	self file: 'main.xsd' namespace: 'urn:t' containing: aString.
	^ self read: 'main.xsd'
]

{ #category : 'running' }
XSSchemaTest >> setUp [

	super setUp.
	files := XSMemoryLocator new
]

{ #category : 'tests - documents' }
XSSchemaTest >> testAddressesOfTheSameFile [
	"An address can have a character as it is or in the form %20. Both lead to the same document."

	| schema |
	#( 'a b.xsd' 'a%20b.xsd' ) do: [ :address |
		self file: address namespace: 'urn:t' containing: '<xs:include schemaLocation="c.xsd"/><xs:element name="a"/>' ].
	self file: 'c.xsd' namespace: 'urn:t' containing: '<xs:include schemaLocation="a b.xsd"/>'.
	schema := self read: 'a%20b.xsd'.
	self assert: schema documents size equals: 2.
	schema := self read: 'a b.xsd'.
	self assert: schema documents size equals: 2
]

{ #category : 'tests - documents' }
XSSchemaTest >> testAnnotationDefinesNothing [
	"An annotation can hold any elements, also some that look like definitions. It can stand in the schema itself or in a definition."

	| key element |
	key := '<xs:key name="k"><xs:selector xpath="b"/><xs:field xpath="@id"/></xs:key>'.
	element := '<xs:element name="a">{1}' , key , '</xs:element>'.
	#( '<xs:annotation><xs:appinfo><key name="k"/><key name="k"/><xs:key name="k"/></xs:appinfo></xs:annotation>'
	   '<xs:annotation><xs:documentation><xs:unique name="u"/><xs:keyref name="r" refer="x"/></xs:documentation></xs:annotation>' )
		do: [ :annotation |
				{
					(element format: { annotation }).
					(annotation , (element format: #( '' ))).
					((element format: #( '' )) , annotation) } do: [ :definitions |
					self assert: (self schemaWith: definitions) identityConstraints size equals: 1 ] ]
]

{ #category : 'tests - documents' }
XSSchemaTest >> testAttributeGroupTwice [
	"The uses of attributes are a set. So a use that comes in on two ways counts once. Two uses of the same declaration are two."

	| groups |
	groups := '<xs:attribute name="g"/><xs:attributeGroup name="c"><xs:attribute name="id"/></xs:attributeGroup><xs:attributeGroup name="a"><xs:attributeGroup ref="t:c"/><xs:attributeGroup ref="t:c"/></xs:attributeGroup><xs:attributeGroup name="b"><xs:attributeGroup ref="t:c"/></xs:attributeGroup>'.
	self
		assert: ((self schemaWith:
				  groups , '<xs:complexType name="d"><xs:attributeGroup ref="t:a"/><xs:attributeGroup ref="t:b"/></xs:complexType>')
				 typeNamed: '{urn:t}d') attributeUses size
		equals: 1.
	self
		assert: ((self schemaWith: groups
				  ,
				  '<xs:complexType name="d"><xs:attributeGroup ref="t:a"/></xs:complexType><xs:complexType name="e"><xs:complexContent><xs:extension base="t:d"><xs:attributeGroup ref="t:b"/></xs:extension></xs:complexContent></xs:complexType>')
				 typeNamed: '{urn:t}e') attributeUses size
		equals: 1.
	self
		refuse: groups , '<xs:complexType name="d"><xs:attribute ref="t:g"/><xs:attribute ref="t:g"/></xs:complexType>'
		for: 'ct-props-correct.4'
]

{ #category : 'tests - components' }
XSSchemaTest >> testAttributeGroupsAndWildcards [

	| type |
	type := (self schemaWith:
		         '<xs:attributeGroup name="g"><xs:attribute name="a" type="xs:int" default="3"/><xs:anyAttribute namespace="##local"/></xs:attributeGroup><xs:complexType name="c"><xs:attributeGroup ref="t:g"/><xs:attribute name="b" use="required"/></xs:complexType>')
		        typeNamed: '{urn:t}c'.
	self assertCollection: (type attributeUses keys collect: [ :each | each localName ]) hasSameElements: #( 'a' 'b' ).
	self assert: (type attributeUses at: (XSName localName: 'a')) constraint value value equals: 3.
	self assert: (type attributeWildcard allows: (XSName localName: 'x')).
	self deny: (type attributeWildcard allows: (XSName namespace: 'urn:t' localName: 'x'))
]

{ #category : 'tests - rules' }
XSSchemaTest >> testAttributes [

	self refuse: '<xs:attribute name="xmlns"/>' for: 'no-xmlns'.
	self refuse: '<xs:attribute name="a" type="xs:int" default="x"/>' for: 'a-props-correct.2'.
	self refuse: '<xs:attribute name="a" type="xs:int" default="1" fixed="1"/>' for: 'src-attribute.1'.
	self
		refuse: '<xs:complexType name="c"><xs:attribute name="a"/><xs:attribute name="a"/></xs:complexType>'
		for: 'ct-props-correct.4'.
	self
		refuse: '<xs:complexType name="c"><xs:attribute name="a" type="xs:ID"/><xs:attribute name="b" type="xs:ID"/></xs:complexType>'
		for: 'ct-props-correct.5'
]

{ #category : 'tests - rules' }
XSSchemaTest >> testDefinitionCannotNeedItself [

	self refuse: '<xs:group name="g"><xs:sequence><xs:group ref="t:g"/></xs:sequence></xs:group>' for: 'mg-props-correct.2'.
	self refuse: '<xs:simpleType name="s"><xs:restriction base="t:s"/></xs:simpleType>' for: 'st-props-correct.2'
]

{ #category : 'tests - rules' }
XSSchemaTest >> testDefinitionsAreUnique [

	self refuse: '<xs:element name="a"/><xs:element name="a"/>' for: 'sch-props-correct.2'.
	self
		refuse: '<xs:simpleType name="a"><xs:restriction base="xs:int"/></xs:simpleType><xs:complexType name="a"/>'
		for: 'sch-props-correct.2'
]

{ #category : 'tests - rules' }
XSSchemaTest >> testDocumentsFollowTheSchemaForSchemas [

	self refuse: '<xs:elment name="a"/>' for: 'cvc-complex-type.2.4'.
	self refuse: '<xs:element name="a" typ="xs:int"/>' for: 'cvc-complex-type.3.2.1'.
	self refuse: '<xs:element name="a b"/>' for: 'cvc-pattern-valid'.
	self refuse: '<xs:element/>' for: 'cvc-complex-type.4'
]

{ #category : 'tests - rules' }
XSSchemaTest >> testElements [

	self refuse: '<xs:element name="a" type="xs:int" fixed="x"/>' for: 'e-props-correct.2'.
	self
		refuse: '<xs:element name="h" type="xs:int"/><xs:element name="a" type="xs:date" substitutionGroup="t:h"/>'
		for: 'e-props-correct.4'.
	self
		refuse: '<xs:element name="a" type="xs:int"><xs:simpleType><xs:restriction base="xs:int"/></xs:simpleType></xs:element>'
		for: 'src-element.3'
]

{ #category : 'tests - rules' }
XSSchemaTest >> testExtension [

	| base |
	base := '<xs:complexType name="b" {1}><xs:sequence><xs:element name="x"/></xs:sequence></xs:complexType><xs:complexType name="d"><xs:complexContent><xs:extension base="t:b"><xs:sequence><xs:element name="{2}"/></xs:sequence></xs:extension></xs:complexContent></xs:complexType>'.
	self assert: ((self schemaWith: (base format: #( '' 'y' ))) typeNamed: '{urn:t}d') particle term particles size equals: 2.
	self refuse: (base format: #( 'final="extension"' 'y' )) for: 'cos-ct-extends.1.1'.
	self refuse: (base format: #( 'mixed="true"' 'y' )) for: 'cos-ct-extends.1.4.3.2.2.1'
]

{ #category : 'tests - documents' }
XSSchemaTest >> testFacetThatDoesNotApplyIsNotUsed [
	"The schema has values of the type, and they are checked while it is read."

	#( 'string' 'boolean' 'double' 'anyURI' 'NMTOKENS' ) do: [ :each |
			#( 'totalDigits' 'fractionDigits' ) do: [ :facet |
					self
						refuse:
							('<xs:simpleType name="a"><xs:restriction base="xs:{1}"><xs:{2} value="1"/></xs:restriction></xs:simpleType><xs:simpleType name="b"><xs:restriction base="t:a"><xs:enumeration value="1"/></xs:restriction></xs:simpleType><xs:attribute name="x" type="t:a" default="1"/>'
								 format: {
										 each.
										 facet })
						for: 'cos-applicable-facets' ] ].
	#( 'minInclusive' 'length' 'totalDigits' ) do: [ :facet |
			self
				refuse:
					('<xs:simpleType name="u"><xs:union memberTypes="xs:int xs:NMTOKENS"/></xs:simpleType><xs:simpleType name="a"><xs:restriction base="t:u"><xs:{1} value="1"/></xs:restriction></xs:simpleType><xs:attribute name="x" type="t:a" default="1 2"/>'
						 format: { facet })
				for: 'cos-applicable-facets' ]
]

{ #category : 'tests - documents' }
XSSchemaTest >> testFiles [
	"The files are in a real directory, since an address has to lead to them."

	| directory schema |
	directory := FileReference newTempFilePrefix: 'schemas' suffix: ''.
	directory ensureCreateDirectory.
	[
		directory / 'types.xsd' writeStreamDo: [ :stream |
				stream
				<<
				'<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:simpleType name="price"><xs:restriction base="xs:decimal"/></xs:simpleType></xs:schema>' ].
		directory / 'order.xsd' writeStreamDo: [ :stream |
				stream
				<<
				'<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:include schemaLocation="types.xsd"/><xs:element name="total" type="price"/></xs:schema>' ].
		directory / 'order.xml' writeStreamDo: [ :stream |
			stream << '<total xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="order.xsd">x</total>' ].
		schema := XSSchema fromFile: directory / 'order.xsd'.
		self assert: (schema validateFile: directory / 'order.xml') problems size equals: 1.
		schema := XSSchemaLoader new
			          locator: (XSFileLocator root: directory);
			          loadHintsInFile: directory / 'order.xml';
			          schema.
		self assert: (schema elementNamed: 'total') type identicalTo: (schema typeNamed: 'price').
		self
			should: [
					XSSchemaLoader new
						locator: (XSFileLocator root: directory / 'other');
						loadFile: directory / 'order.xsd';
						schema ]
			raise: XSInvalidSchema ] ensure: [ directory deleteAll ]
]

{ #category : 'tests - documents' }
XSSchemaTest >> testFilesInMemory [
	"The path is only in this file system, and not on the disk."

	| directory schema |
	directory := FileSystem memory root / 'schemas of a test'.
	directory ensureCreateDirectory.
	directory / 'a b.xsd' writeStreamDo: [ :stream |
			stream
			<<
			'<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:include schemaLocation="c.xsd"/><xs:element name="a" type="s"/></xs:schema>' ].
	directory / 'c.xsd' writeStreamDo: [ :stream |
			stream
			<<
			'<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:include schemaLocation="a b.xsd"/><xs:simpleType name="s"><xs:restriction base="xs:int"/></xs:simpleType></xs:schema>' ].
	directory / 'a.xml' writeStreamDo: [ :stream |
		stream << '<a xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="a b.xsd">1</a>' ].
	schema := XSSchema fromFile: directory / 'a b.xsd'.
	self assert: schema documents size equals: 2.
	self assert: (schema validateFile: directory / 'a.xml') isValid.
	{
		(XSFileLocator root: directory).
		(XSMemoryLocator new , XSFileLocator new) } do: [ :locator |
			schema := XSSchemaLoader new
				          locator: locator;
				          loadHintsInFile: directory / 'a.xml';
				          schema.
			self assert: (schema elementNamed: 'a') type identicalTo: (schema typeNamed: 's') ].
	self
		should: [
				XSSchemaLoader new
					locator: (XSFileLocator root: FileSystem disk root);
					loadFile: directory / 'a b.xsd';
					schema ]
		raise: XSInvalidSchema
]

{ #category : 'tests - documents' }
XSSchemaTest >> testFilesWithSpecialNames [
	"A path can have letters outside of ASCII, and characters that have the form %20 in an address, also both together."

	| root |
	root := FileSystem memory root.
	#( 'a' 'é' 'a b' 'é b' 'Été 2024' 'é#b' 'é?b' 'é%b' '100%' 'é%20b' 'a+b' 'é+ b' '日本 語' ) do: [ :name |
			| file |
			file := (root / name) ensureCreateDirectory / (name , '.xsd').
			file writeStreamDo: [ :stream |
				stream << '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="a"/></xs:schema>' ].
			self assert: ((XSUri forFile: file) asFileReferenceIn: root fileSystem) equals: file.
			self assert: (XSSchema fromFile: file) elements size equals: 1 ]
]

{ #category : 'tests - rules' }
XSSchemaTest >> testIdentityConstraints [

	self
		refuse: '<xs:element name="a"><xs:key name="k"><xs:selector xpath="/b"/><xs:field xpath="@id"/></xs:key></xs:element>'
		for: 'c-selector-xpath'.
	self
		refuse:
		'<xs:element name="a"><xs:key name="k"><xs:selector xpath="b"/><xs:field xpath="@id"/></xs:key><xs:keyref name="r" refer="t:k"><xs:selector xpath="c"/><xs:field xpath="@x"/><xs:field xpath="@y"/></xs:keyref></xs:element>'
		for: 'c-props-correct.2'
]

{ #category : 'tests - documents' }
XSSchemaTest >> testImport [

	| schema |
	self file: 'other.xsd' namespace: 'urn:other' containing: '<xs:element name="b" type="xs:date"/>'.
	schema := self schemaWith:
		          '<xs:import namespace="urn:other" schemaLocation="other.xsd"/><xs:complexType name="c"><xs:sequence><xs:element xmlns:o="urn:other" ref="o:b"/></xs:sequence></xs:complexType>'.
	self assert: (schema elementNamed: '{urn:other}b') type identicalTo: (XSBuiltInTypes named: 'date').
	self assert: schema namespaces equals: #( 'urn:t' 'urn:other' ) asSet
]

{ #category : 'tests - documents' }
XSSchemaTest >> testInclude [

	| schema |
	self
		file: 'types.xsd'
		namespace: 'urn:t'
		containing: '<xs:simpleType name="size"><xs:restriction base="xs:int"/></xs:simpleType>'.
	schema := self schemaWith: '<xs:include schemaLocation="types.xsd"/><xs:element name="a" type="t:size"/>'.
	self assert: (schema elementNamed: '{urn:t}a') type identicalTo: (schema typeNamed: '{urn:t}size').
	self assert: schema documents size equals: 2
]

{ #category : 'tests - documents' }
XSSchemaTest >> testIncludeInACircle [

	| schema |
	self
		file: 'other.xsd'
		namespace: 'urn:t'
		containing: '<xs:include schemaLocation="main.xsd"/><xs:element name="b" type="t:size"/>'.
	schema := self schemaWith:
		          '<xs:include schemaLocation="other.xsd"/><xs:simpleType name="size"><xs:restriction base="xs:int"/></xs:simpleType>'.
	self assert: (schema elementNamed: '{urn:t}b') type identicalTo: (schema typeNamed: '{urn:t}size')
]

{ #category : 'tests - documents' }
XSSchemaTest >> testIncludeOfAnotherNamespaceIsRefused [

	self file: 'other.xsd' namespace: 'urn:other' containing: ''.
	self refuse: '<xs:include schemaLocation="other.xsd"/>' for: 'src-include.2.1'
]

{ #category : 'tests - documents' }
XSSchemaTest >> testIncludeWithoutNamespaceTakesTheNamespace [
	"This is called a chameleon schema."

	| schema |
	self
		file: 'types.xsd'
		namespace: ''
		containing: '<xs:simpleType name="size"><xs:restriction base="xs:int"/></xs:simpleType><xs:element name="b" type="size"/>'.
	schema := self schemaWith: '<xs:include schemaLocation="types.xsd"/>'.
	self assert: (schema elementNamed: '{urn:t}b') type identicalTo: (schema typeNamed: '{urn:t}size')
]

{ #category : 'tests - documents' }
XSSchemaTest >> testLocationWithSpecialCharacters [
	"These locations lead to the same file."

	| directory |
	directory := FileSystem memory root.
	directory / 'é a.xsd' writeStreamDo: [ :stream |
		stream << '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="a"/></xs:schema>' ].
	#( 'é%20a.xsd' 'é a.xsd' '%C3%A9%20a.xsd' '%c3%a9 a.xsd' ) doWithIndex: [ :location :index |
			| file |
			file := directory / ('main{1}.xsd' format: { index }).
			file writeStreamDo: [ :stream |
				stream << '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:include schemaLocation="' << location
				<< '"/></xs:schema>' ].
			self assert: (XSSchema fromFile: file) elements size equals: 1 ]
]

{ #category : 'tests - documents' }
XSSchemaTest >> testNameOfANamespaceWithoutImportIsRefused [

	self refuse: '<xs:element xmlns:o="urn:other" name="a" type="o:b"/>' for: 'src-resolve.4'
]

{ #category : 'tests - documents' }
XSSchemaTest >> testNetworkLocatorWithSpecialCharacters [
	"The server is in this image. An address can have characters that a strict URI has not."

	| server names |
	names := OrderedCollection new.
	server := ZnServer on: 0.
	server
		bindingAddress: NetNameResolver loopBackAddress;
		onRequestRespond: [ :request |
				names add: request uri pathSegments last.
				ZnResponse ok: (ZnEntity bytes: #[ 60 97 47 62 ]) ];
		start.
	[
		#( 'é%20a.xsd' 'é a.xsd' '%C3%A9%20a.xsd' 'a%.xsd' ) do: [ :each |
				| address |
				address := 'http://127.0.0.1:{1}/{2}' format: {
						           server port.
						           each }.
				self assert: (XSNetworkLocator new contentsAt: address namespace: nil) equals: #[ 60 97 47 62 ] ] ] ensure: [ server stop ].
	self assert: names asArray equals: #( 'é a.xsd' 'é a.xsd' 'é a.xsd' 'a%.xsd' )
]

{ #category : 'tests - documents' }
XSSchemaTest >> testNormalizedAddresses [

	| normalize |
	normalize := [ :each | (XSUri from: each) normalized asString ].
	self assert: (normalize value: 'file:/a b/%7ex%2fy.xsd') equals: 'file:///a%20b/~x%2Fy.xsd'.
	self assert: (normalize value: 'http://Example.org/é%.xsd?q=1#f') equals: 'http://example.org/%C3%A9%25.xsd?q=1#f'.
	self assert: (normalize value: 'file:///%C3%a9.xsd') equals: (normalize value: 'file:///é.xsd').
	self assert: (normalize value: 'http://Me:Secret@Example.org/') equals: 'http://Me:Secret@example.org/'.
	self assert: (normalize value: 'types.xsd') equals: 'types.xsd'
]

{ #category : 'tests - components' }
XSSchemaTest >> testNotationNeedsEnumeration [

	self refuse: '<xs:element name="a" type="xs:NOTATION"/>' for: 'enumeration-required-notation'.
	self refuse: '<xs:attribute name="a" type="xs:NOTATION"/>' for: 'enumeration-required-notation'.
	self refuse: '<xs:simpleType name="l"><xs:list itemType="xs:NOTATION"/></xs:simpleType>' for: 'enumeration-required-notation'.
	self
		refuse: '<xs:complexType name="c"><xs:simpleContent><xs:extension base="xs:NOTATION"/></xs:simpleContent></xs:complexType>'
		for: 'enumeration-required-notation'.
	self schemaWith:
		'<xs:notation name="gif" public="image/gif"/><xs:simpleType name="n"><xs:restriction base="xs:NOTATION"><xs:enumeration value="t:gif"/></xs:restriction></xs:simpleType><xs:attribute name="a" type="t:n"/>'
]

{ #category : 'tests - documents' }
XSSchemaTest >> testNothingIsReadFromTheNetwork [
	"The loader asks its locator only. The null locator finds nothing."

	self assert: (XSLocator new contentsAt: 'http://www.w3.org/2001/xml.xsd' namespace: nil) isNil.
	self assert: (XSFileLocator new contentsAt: 'http://www.w3.org/2001/xml.xsd' namespace: nil) isNil
]

{ #category : 'tests - documents' }
XSSchemaTest >> testProblemKnowsItsPlace [

	self file: 'main.xsd' namespace: 'urn:t' containing: '
  <xs:element name="a" type="t:none"/>'.
	self should: [ self read: 'main.xsd' ] raise: XSInvalidSchema withExceptionDo: [ :error |
			| problem |
			problem := error problems first.
			self
				assert: {
						problem uri.
						problem line.
						problem column.
						problem rule }
				equals: #( 'http://example.org/main.xsd' 2 3 'src-resolve.1' ) ]
]

{ #category : 'tests - documents' }
XSSchemaTest >> testRedefine [

	| schema type |
	self
		file: 'types.xsd'
		namespace: 'urn:t'
		containing:
		'<xs:complexType name="c"><xs:sequence><xs:element name="x"/></xs:sequence></xs:complexType><xs:element name="a" type="t:c"/>'.
	schema := self schemaWith:
		          '<xs:redefine schemaLocation="types.xsd"><xs:complexType name="c"><xs:complexContent><xs:extension base="t:c"><xs:sequence><xs:element name="y"/></xs:sequence></xs:extension></xs:complexContent></xs:complexType></xs:redefine>'.
	type := (schema elementNamed: '{urn:t}a') type.
	self assert: type identicalTo: (schema typeNamed: '{urn:t}c').
	self assert: type particle term particles size equals: 2
]

{ #category : 'tests - documents' }
XSSchemaTest >> testRedefineHasToDerive [

	self
		file: 'types.xsd'
		namespace: 'urn:t'
		containing: '<xs:simpleType name="s"><xs:restriction base="xs:string"/></xs:simpleType>'.
	self
		refuse:
		'<xs:redefine schemaLocation="types.xsd"><xs:simpleType name="s"><xs:restriction base="xs:string"/></xs:simpleType></xs:redefine>'
		for: 'src-redefine.5'
]

{ #category : 'tests - documents' }
XSSchemaTest >> testRedefineOfAnIncludedDocument [
	"The type is two includes away from the document that is redefined. The last one leads back to the first."

	| schema |
	self file: 'first.xsd' namespace: 'urn:t' containing: '<xs:include schemaLocation="second.xsd"/>'.
	self file: 'second.xsd' namespace: 'urn:t' containing: '<xs:include schemaLocation="third.xsd"/>'.
	self
		file: 'third.xsd'
		namespace: 'urn:t'
		containing: '<xs:include schemaLocation="first.xsd"/><xs:simpleType name="s"><xs:restriction base="xs:string"/></xs:simpleType>'.
	schema := self schemaWith:
		          '<xs:redefine schemaLocation="first.xsd"><xs:simpleType name="s"><xs:restriction base="t:s"><xs:maxLength value="3"/></xs:restriction></xs:simpleType></xs:redefine>'.
	self should: [ (schema typeNamed: '{urn:t}s') typedValueFrom: 'abcd' ] raise: XSInvalidValue
]

{ #category : 'tests - documents' }
XSSchemaTest >> testRedefineTwice [

	| schema |
	self
		file: 'first.xsd'
		namespace: 'urn:t'
		containing: '<xs:simpleType name="s"><xs:restriction base="xs:string"/></xs:simpleType>'.
	self
		file: 'second.xsd'
		namespace: 'urn:t'
		containing:
		'<xs:redefine schemaLocation="first.xsd"><xs:simpleType name="s"><xs:restriction base="t:s"><xs:minLength value="2"/></xs:restriction></xs:simpleType></xs:redefine>'.
	schema := self schemaWith:
		          '<xs:redefine schemaLocation="second.xsd"><xs:simpleType name="s"><xs:restriction base="t:s"><xs:maxLength value="3"/></xs:restriction></xs:simpleType></xs:redefine>'.
	#( 'a' 'abcd' ) do: [ :each | self should: [ (schema typeNamed: '{urn:t}s') typedValueFrom: each ] raise: XSInvalidValue ].
	self assert: ((schema typeNamed: '{urn:t}s') typedValueFrom: 'abc') value equals: 'abc'
]

{ #category : 'tests - documents' }
XSSchemaTest >> testRedefineWithIdentityConstraint [
	"The key stands in the redefine itself, in a type and in a group."

	| list schema |
	list := '<xs:sequence>{2}<xs:element name="list"><xs:complexType><xs:sequence><xs:element name="i" maxOccurs="9" type="xs:int"/></xs:sequence></xs:complexType><xs:key name="{1}"><xs:selector xpath="i"/><xs:field xpath="."/></xs:key></xs:element></xs:sequence>'.
	self
		file: 'types.xsd'
		namespace: 'urn:t'
		containing:
		'<xs:complexType name="c"/><xs:group name="g"><xs:sequence/></xs:group><xs:element name="a" type="t:c"/><xs:element name="b"><xs:complexType><xs:group ref="t:g"/></xs:complexType></xs:element>'.
	schema := self schemaWith:
		          ('<xs:redefine schemaLocation="types.xsd"><xs:complexType name="c"><xs:complexContent><xs:extension base="t:c">{1}</xs:extension></xs:complexContent></xs:complexType><xs:group name="g">{2}</xs:group></xs:redefine>'
			           format: {
					           (list format: #( 'k' '' )).
					           (list format: #( 'l' '<xs:group ref="t:g"/>' )) }).
	#( 'a' 'b' ) do: [ :each |
			| document problems |
			document := '<t:{1} xmlns:t="urn:t"><list><i>1</i><i>{2}</i></list></t:{1}>'.
			self assert: (schema validate: (document format: {
							  each.
							  '2' })) isValid.
			problems := (schema validate: (document format: {
						              each.
						              '1' })) problems.
			self assert: (problems collect: [ :problem | problem rule ] as: Array) equals: #( 'cvc-identity-constraint.4.2.2' ) ]
]

{ #category : 'tests - documents' }
XSSchemaTest >> testRedefinedGroupWithAnExample [
	"The reference in the annotation is only text for people."

	self file: 'types.xsd' namespace: 'urn:t' containing: '<xs:group name="g"><xs:sequence/></xs:group>'.
	self
		assert: (self schemaWith:
				 '<xs:redefine schemaLocation="types.xsd"><xs:group name="g"><xs:annotation><xs:documentation><xs:group ref="t:g"/></xs:documentation></xs:annotation><xs:sequence><xs:group ref="t:g"/></xs:sequence></xs:group></xs:redefine>')
				groups size
		equals: 1
]

{ #category : 'tests - components' }
XSSchemaTest >> testSubstitutionGroup [

	| schema head |
	schema := self schemaWith:
		          '<xs:element name="h"/><xs:element name="m" substitutionGroup="t:h"/><xs:element name="n" substitutionGroup="t:m"/><xs:element name="p" abstract="true" substitutionGroup="t:h"/>'.
	head := schema elementNamed: '{urn:t}h'.
	self assertCollection: (head declarations collect: [ :each | each name localName ]) hasSameElements: #( 'h' 'm' 'n' )
]
