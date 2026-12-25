"
I answer the sets of characters that the regular expressions of XML Schema name: the general categories and the blocks of Unicode, and the characters of XML names.

The categories are those of Unicode 4.0.0, which was current when the second edition of XML Schema 1.0 was published. I hold them myself, because the table of a Pharo image changes with its version. The blocks are those of the table in appendix F of the standard. The characters of names are those of XML 1.0, second edition.

	(XSUnicode categoryNamed: 'Lu') includesCode: $A asInteger. ""true""
	(XSUnicode blockNamed: 'Greek') includesCode: 16r3B1. ""true""
"
Class {
	#name : 'XSUnicode',
	#superclass : 'Object',
	#classInstVars : [
		'categories',
		'blocks',
		'initialNameCharacters',
		'nameCharacters'
	],
	#category : 'XML-Schema-Regex',
	#package : 'XML-Schema',
	#tag : 'Regex'
}

{ #category : 'accessing' }
XSUnicode class >> blockNamed: aString [
	"Answer the characters of a block such as 'BasicLatin', without the prefix Is. Answer nil when the table of the standard has no such block."

	^ self blocks at: aString ifAbsent: [ nil ]
]

{ #category : 'data' }
XSUnicode class >> blockTable [
	"The names of the blocks and their ranges, after the table in appendix F of the standard."

	^ 'BasicLatin 0000-007F
	Latin-1Supplement 0080-00FF
	LatinExtended-A 0100-017F
	LatinExtended-B 0180-024F
	IPAExtensions 0250-02AF
	SpacingModifierLetters 02B0-02FF
	CombiningDiacriticalMarks 0300-036F
	Greek 0370-03FF
	Cyrillic 0400-04FF
	Armenian 0530-058F
	Hebrew 0590-05FF
	Arabic 0600-06FF
	Syriac 0700-074F
	Thaana 0780-07BF
	Devanagari 0900-097F
	Bengali 0980-09FF
	Gurmukhi 0A00-0A7F
	Gujarati 0A80-0AFF
	Oriya 0B00-0B7F
	Tamil 0B80-0BFF
	Telugu 0C00-0C7F
	Kannada 0C80-0CFF
	Malayalam 0D00-0D7F
	Sinhala 0D80-0DFF
	Thai 0E00-0E7F
	Lao 0E80-0EFF
	Tibetan 0F00-0FFF
	Myanmar 1000-109F
	Georgian 10A0-10FF
	HangulJamo 1100-11FF
	Ethiopic 1200-137F
	Cherokee 13A0-13FF
	UnifiedCanadianAboriginalSyllabics 1400-167F
	Ogham 1680-169F
	Runic 16A0-16FF
	Khmer 1780-17FF
	Mongolian 1800-18AF
	LatinExtendedAdditional 1E00-1EFF
	GreekExtended 1F00-1FFF
	GeneralPunctuation 2000-206F
	SuperscriptsandSubscripts 2070-209F
	CurrencySymbols 20A0-20CF
	CombiningMarksforSymbols 20D0-20FF
	LetterlikeSymbols 2100-214F
	NumberForms 2150-218F
	Arrows 2190-21FF
	MathematicalOperators 2200-22FF
	MiscellaneousTechnical 2300-23FF
	ControlPictures 2400-243F
	OpticalCharacterRecognition 2440-245F
	EnclosedAlphanumerics 2460-24FF
	BoxDrawing 2500-257F
	BlockElements 2580-259F
	GeometricShapes 25A0-25FF
	MiscellaneousSymbols 2600-26FF
	Dingbats 2700-27BF
	BraillePatterns 2800-28FF
	CJKRadicalsSupplement 2E80-2EFF
	KangxiRadicals 2F00-2FDF
	IdeographicDescriptionCharacters 2FF0-2FFF
	CJKSymbolsandPunctuation 3000-303F
	Hiragana 3040-309F
	Katakana 30A0-30FF
	Bopomofo 3100-312F
	HangulCompatibilityJamo 3130-318F
	Kanbun 3190-319F
	BopomofoExtended 31A0-31BF
	EnclosedCJKLettersandMonths 3200-32FF
	CJKCompatibility 3300-33FF
	CJKUnifiedIdeographsExtensionA 3400-4DB5
	CJKUnifiedIdeographs 4E00-9FFF
	YiSyllables A000-A48F
	YiRadicals A490-A4CF
	HangulSyllables AC00-D7A3
	PrivateUse E000-F8FF
	CJKCompatibilityIdeographs F900-FAFF
	AlphabeticPresentationForms FB00-FB4F
	ArabicPresentationForms-A FB50-FDFF
	CombiningHalfMarks FE20-FE2F
	CJKCompatibilityForms FE30-FE4F
	SmallFormVariants FE50-FE6F
	ArabicPresentationForms-B FE70-FEFE
	Specials FEFF-FEFF,FFF0-FFFD
	HalfwidthandFullwidthForms FF00-FFEF'
]

{ #category : 'accessing' }
XSUnicode class >> blocks [

	^ blocks ifNil: [ blocks := self readBlocks ]
]

{ #category : 'accessing' }
XSUnicode class >> categories [

	^ categories ifNil: [ categories := self readCategories ]
]

{ #category : 'accessing' }
XSUnicode class >> categoryNamed: aString [
	"Answer the characters of a general category such as 'Lu', or of a group of them such as 'L'. Answer nil when Unicode has no such category."

	^ self categories at: aString ifAbsent: [ nil ]
]

{ #category : 'data' }
XSUnicode class >> categoryRuns [
	"The general categories of all code points in order, after the file UnicodeData.txt of Unicode 4.0.0. See THIRD-PARTY.md for its licence."

	^ 'Cc20 Zs Po3 Sc Po3 Ps Pe Po Sm Po Pd Po2 NdA Po2 Sm3 Po2 Lu1A Ps Po Pe Sk Pc Sk Ll1A Ps Sm Pe Sm Cc21 Zs Po Sc4 So2 Sk So Ll Pi Sm Cf So Sk So Sm No2 Sk Ll So Po Sk No Ll Pf No3 Po Lu17 Sm Lu7 Ll18 Sm Ll8 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu2 Ll Lu Ll Lu Ll3 Lu2 Ll Lu Ll Lu2 Ll Lu3 Ll2 Lu4 Ll Lu2 Ll Lu3 Ll3 Lu2 Ll Lu2 Ll Lu Ll Lu Ll Lu2 Ll Lu Ll2 Lu Ll Lu2 Ll Lu3 Ll Lu Ll Lu2 Ll2 Lo Lu Ll3 Lo4 Lu Lt Ll Lu Lt Ll Lu Lt Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 Lu Lt Ll Lu Ll Lu3 Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll4 Cn19 Ll60 Lm12 Sk4 LmC SkE Lm5 Sk9 Lm Sk11 Mn58 Cn5 Mn13 Cn4 Sk2 Cn4 Lm Cn3 Po Cn5 Sk2 Lu Po Lu3 Cn Lu Cn Lu2 Ll Lu11 Cn Lu9 Ll23 Cn Ll2 Lu3 Ll3 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll5 Lu Ll Sm Lu Ll Lu2 Ll Cn4 Lu30 Ll30 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll So Mn4 Cn Me2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu2 Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Cn Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Cn2 Lu Ll Cn6 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Cn21 Lu26 Cn2 Lm Po6 Cn Ll27 Cn Po Pd Cn6 Mn11 Cn Mn17 Cn Mn3 Po Mn Po Mn2 Po Mn CnB Lo1B Cn5 Lo3 Po2 CnB Cf4 Cn8 Po2 So2 Mn6 Cn5 Po Cn3 Po Cn Lo1A Cn5 Lm LoA MnE Cn7 NdA Po4 Lo2 Mn Lo63 Po Lo Mn7 Cf Me Mn6 Lm2 Mn2 So Mn4 Lo2 NdA Lo3 So2 Lo PoE Cn Cf Lo Mn Lo1E Mn1B Cn2 Lo3 Cn30 Lo26 MnB Lo Cn14F Mn2 Mc Lo36 Cn2 Mn Lo Mc3 Mn8 Mc4 Mn Cn2 Lo Mn4 Cn3 LoA Mn2 Po2 NdA Po Cn10 Mn Mc2 Cn Lo8 Cn2 Lo2 Cn2 Lo16 Cn Lo7 Cn Lo Cn3 Lo4 Cn2 Mn Lo Mc3 Mn4 Cn2 Mc2 Cn2 Mc2 Mn Cn9 Mc Cn4 Lo2 Cn Lo3 Mn2 Cn2 NdA Lo2 Sc2 No6 So Cn6 Mn2 Mc Cn Lo6 Cn4 Lo2 Cn2 Lo16 Cn Lo7 Cn Lo2 Cn Lo2 Cn Lo2 Cn2 Mn Cn Mc3 Mn2 Cn4 Mn2 Cn2 Mn3 CnB Lo4 Cn Lo Cn7 NdA Mn2 Lo3 CnC Mn2 Mc Cn Lo9 Cn Lo3 Cn Lo16 Cn Lo7 Cn Lo2 Cn Lo5 Cn2 Mn Lo Mc3 Mn5 Cn Mn2 Mc Cn Mc2 Mn Cn2 Lo CnF Lo2 Mn2 Cn2 NdA Cn Sc CnF Mn Mc2 Cn Lo8 Cn2 Lo2 Cn2 Lo16 Cn Lo7 Cn Lo2 Cn Lo5 Cn2 Mn Lo Mc Mn Mc Mn3 Cn3 Mc2 Cn2 Mc2 Mn Cn8 Mn Mc Cn4 Lo2 Cn Lo3 Cn4 NdA So Lo Cn10 Mn Lo Cn Lo6 Cn3 Lo3 Cn Lo4 Cn3 Lo2 Cn Lo Cn Lo2 Cn3 Lo2 Cn3 Lo3 Cn3 Lo8 Cn Lo3 Cn4 Mc2 Mn Mc2 Cn3 Mc3 Cn Mc3 Mn Cn9 Mc CnF Nd9 No3 So6 Sc So Cn6 Mc3 Cn Lo8 Cn Lo3 Cn Lo17 Cn LoA Cn Lo5 Cn4 Mn3 Mc4 Cn Mn3 Cn Mn4 Cn7 Mn2 Cn9 Lo2 Cn4 NdA Cn12 Mc2 Cn Lo8 Cn Lo3 Cn Lo17 Cn LoA Cn Lo5 Cn2 Mn Lo Mc Mn Mc5 Cn Mn Mc2 Cn Mc2 Mn2 Cn7 Mc2 Cn7 Lo Cn Lo2 Cn4 NdA Cn12 Mc2 Cn Lo8 Cn Lo3 Cn Lo17 Cn Lo10 Cn4 Mc3 Mn3 Cn2 Mc3 Cn Mc3 Mn Cn9 Mc Cn8 Lo2 Cn4 NdA Cn12 Mc2 Cn Lo12 Cn3 Lo18 Cn Lo9 Cn Lo Cn2 Lo7 Cn3 Mn Cn4 Mc3 Mn3 Cn Mn Cn Mc8 Cn12 Mc2 Po CnC Lo30 Mn Lo2 Mn7 Cn4 Sc Lo6 Lm Mn8 Po NdA Po2 Cn25 Lo2 Cn Lo Cn2 Lo2 Cn Lo Cn2 Lo Cn6 Lo4 Cn Lo7 Cn Lo3 Cn Lo Cn Lo Cn2 Lo2 Cn Lo4 Mn Lo2 Mn6 Cn Mn2 Lo Cn2 Lo5 Cn Lm Cn Mn6 Cn2 NdA Cn2 Lo2 Cn22 Lo So3 PoF So5 Mn2 So6 NdA NoA So Mn So Mn So Mn Ps Pe Ps Pe Mc2 Lo8 Cn Lo22 Cn6 MnE Mc Mn5 Po Mn2 Lo4 Cn4 Mn8 Cn Mn24 Cn So8 Mn So6 Cn2 So Cn30 Lo22 Cn Lo5 Cn Lo2 Cn Mc Mn4 Mc Mn Cn3 Mn2 Mc Mn Cn6 NdA Po6 Lo6 Mc2 Mn2 Cn46 Lu26 CnA Lo29 Cn2 Po Cn4 Lo5A Cn5 Lo44 Cn5 Lo52 Cn6 Lo7 Cn Lo3F Cn Lo Cn Lo4 Cn2 Lo7 Cn Lo Cn Lo4 Cn2 Lo27 Cn Lo Cn Lo4 Cn2 Lo1F Cn Lo Cn Lo4 Cn2 Lo7 Cn Lo Cn Lo4 Cn2 Lo7 Cn Lo7 Cn Lo17 Cn Lo1F Cn Lo Cn Lo4 Cn2 Lo7 Cn Lo27 Cn Lo13 Cn6 Po8 Nd9 NoB Cn23 Lo55 CnC Lo26C Po2 Lo8 Cn9 Zs Lo1A Ps Pe Cn3 Lo4B Po3 Nl3 CnF LoD Cn Lo4 Mn3 CnB Lo12 Mn3 Po2 Cn9 Lo12 Mn2 CnC LoD Cn Lo3 Cn Mn2 CnC Lo34 Cf2 Mc Mn7 Mc8 Mn Mc2 MnB Po3 Lm Po3 Sc Lo Mn Cn2 NdA Cn6 NoA Cn6 Po6 Pd Po4 Mn3 Zs Cn NdA Cn6 Lo23 Lm Lo34 Cn8 Lo29 Mn Cn56 Lo1D Cn3 Mn3 Mc4 Mn2 Mc3 Cn4 Mc2 Mn Mc6 Mn3 Cn4 So Cn3 Po2 NdA Lo1E Cn2 Lo5 Cn6B So20 Cn300 Ll2C Lm36 LlA Cn94 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll7 Cn4 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Cn6 Ll8 Lu8 Ll6 Cn2 Lu6 Cn2 Ll8 Lu8 Ll8 Lu8 Ll6 Cn2 Lu6 Cn2 Ll8 Cn Lu Cn Lu Cn Lu Cn Lu Ll8 Lu8 LlE Cn2 Ll8 Lt8 Ll8 Lt8 Ll8 Lt8 Ll5 Cn Ll2 Lu4 Lt Sk Ll Sk3 Ll3 Cn Ll2 Lu4 Lt Sk3 Ll4 Cn2 Ll2 Lu4 Cn Sk3 Ll8 Lu5 Sk3 Cn2 Ll3 Cn Ll2 Lu4 Lt Sk2 Cn ZsC Cf4 Pd6 Po2 Pi Pf Ps Pi2 Pf Ps Pi Po8 Zl Zp Cf5 Zs Po9 Pi Pf Po4 Pc2 Po3 Sm Ps Pe PoB Sm Po Pc Cn2 Po Cn7 Zs Cf4 Cn6 Cf6 No Ll Cn2 No6 Sm3 Ps Pe Ll NoA Sm3 Ps Pe Cn11 Sc12 Cn1E MnD Me4 Mn Me3 Mn6 Cn15 So2 Lu So4 Lu So2 Ll Lu3 Ll2 Lu3 Ll So Lu So3 Lu5 So6 Lu So Lu So Lu So Lu4 So Ll Lu2 So Lu Ll Lo4 Ll So2 Cn Ll Lu2 Sm5 Lu Ll4 So Sm Cn7 NoD Nl24 CnC Sm5 So5 Sm2 So4 Sm So2 Sm So2 Sm So7 Sm So1F Sm2 So2 Sm So Sm So1F Sm10C So8 Sm4 So14 Sm2 So7 Ps Pe So51 Sm So1E Sm19 Ps Pe Po So1A Cn2F So27 Cn19 SoB Cn15 No3C So4E No16 SoB7 Sm So9 Sm So36 Sm8 So18 Cn So56 Sm SoE Cn2 So12 CnE So2 Cn5F So4 Cn So4 Cn2 So1C Cn So23 Cn So Cn So4 Cn3 So Cn So7 Cn2 So7 Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe No1E So Cn3 So18 Cn SoE Cn11 Sm16 Ps Pe Ps Pe Ps Pe Cn4 Sm10 So100 Sm83 Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Sm3F Ps Pe Ps Pe Sm20 Ps Pe Sm102 SoE Cn372 So1A Cn So59 CnC SoD6 Cn1A SoC Cn4 Zs Po3 So Lm Lo Nl Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe So2 Ps Pe Ps Pe Ps Pe Ps Pe Pd Ps Pe2 So Nl9 Mn6 Pd Lm5 So2 Nl3 Lm Lo Po So2 Cn Lo56 Cn2 Mn2 Sk2 Lm2 Lo Pd Lo5A Pc Lm3 Lo Cn5 Lo28 Cn4 Lo5E Cn So2 No4 SoA Lo18 Cn38 Lo10 So1F Cn NoA So1A CnC So NoF So1E Cn So NoA So27 NoF So3F Cn So100 Lo19B6 CnA So40 Lo51A6 Cn5A Lo48D Cn3 So37 Cn739 Lo2BA4 Cn5C Cs800 Co1900 Lo12E Cn2 Lo3B Cn95 Ll7 CnC Ll5 Cn5 Lo Mn LoA Sm LoD Cn Lo5 Cn Lo Cn Lo2 Cn Lo2 Cn Lo6C Cn21 Lo16B Ps Pe Cn10 Lo40 Cn2 Lo36 Cn28 LoC Sc So Cn2 Mn10 Cn10 Mn4 CnC Po Pd2 Pc2 Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Po2 Ps Pe Po4 Pc3 Po3 Cn Po4 Pd Ps Pe Ps Pe Ps Pe Po3 Sm Pd Sm3 Cn Po Sc Po2 Cn4 Lo5 Cn Lo87 Cn2 Cf Cn Po3 Sc Po3 Ps Pe Po Sm Po Pd Po2 NdA Po2 Sm3 Po2 Lu1A Ps Po Pe Sk Pc Sk Ll1A Ps Sm Pe Sm Ps Pe Po Ps Pe Po Pc LoA Lm Lo2D Lm2 Lo1F Cn3 Lo6 Cn2 Lo6 Cn2 Lo6 Cn2 Lo3 Cn3 Sc2 Sm Sk So Sc2 Cn So Sm4 So2 CnA Cf3 So2 Cn2 LoC Cn Lo1A Cn Lo13 Cn Lo2 Cn LoF Cn2 LoE Cn22 Lo7B Cn5 Po2 So Cn4 No2D Cn3 So9 Cn1C0 Lo1F Cn No4 CnC Lo1A Nl Cn35 Lo1E Cn Po Cn60 Lu28 Ll28 Lo4E Cn2 NdA Cn356 Lo6 Cn2 Lo Cn Lo2C Cn Lo2 Cn3 Lo Cn2 Lo CnC7C0 SoF6 CnA So27 Cn3 So3B Mc2 Mn3 So3 Mc6 Cf8 Mn8 So2 Mn7 So1E Mn4 So30 Cn122 So57 CnA9 Lu1A Ll1A Lu1A Ll7 Cn Ll12 Lu1A Ll1A Lu Cn Lu2 Cn2 Lu Cn2 Lu2 Cn2 Lu4 Cn Lu8 Ll4 Cn Ll Cn Ll7 Cn LlB Lu1A Ll1A Lu2 Cn Lu4 Cn2 Lu8 Cn Lu7 Cn Ll1A Lu2 Cn Lu4 Cn Lu5 Cn Lu Cn3 Lu7 Cn Ll1A Lu1A Ll1A Lu1A Ll1A Lu1A Ll1A Lu1A Ll1A Lu1A Ll1A Lu1A Ll1A Cn4 Lu19 Sm Ll19 Sm Ll6 Lu19 Sm Ll19 Sm Ll6 Lu19 Sm Ll19 Sm Ll6 Lu19 Sm Ll19 Sm Ll6 Lu19 Sm Ll19 Sm Ll6 Cn4 Nd32 Cn2800 LoA6D7 Cn5129 Lo21E CnB05E3 Cf Cn1E Cf60 Cn80 MnF0 CnFE10 CoFFFE Cn2 CoFFFE Cn2'
]

{ #category : 'accessing' }
XSUnicode class >> initialNameCharacters [
	"The characters of \i: letters, underscore and colon."

	^ initialNameCharacters ifNil: [ initialNameCharacters := self readRanges: self initialNameRanges ]
]

{ #category : 'data' }
XSUnicode class >> initialNameRanges [
	"The productions Letter, underscore and colon of XML 1.0, second edition, appendix B."

	^ '3A 41-5A 5F 61-7A C0-D6 D8-F6 F8-131 134-13E 141-148 14A-17E 180-1C3 1CD-1F0 1F4-1F5 1FA-217 250-2A8 2BB-2C1 386 388-38A 38C 38E-3A1 3A3-3CE 3D0-3D6 3DA 3DC 3DE 3E0 3E2-3F3 401-40C 40E-44F 451-45C 45E-481 490-4C4 4C7-4C8 4CB-4CC 4D0-4EB 4EE-4F5 4F8-4F9 531-556 559 561-586 5D0-5EA 5F0-5F2 621-63A 641-64A 671-6B7 6BA-6BE 6C0-6CE 6D0-6D3 6D5 6E5-6E6 905-939 93D 958-961 985-98C 98F-990 993-9A8 9AA-9B0 9B2 9B6-9B9 9DC-9DD 9DF-9E1 9F0-9F1 A05-A0A A0F-A10 A13-A28 A2A-A30 A32-A33 A35-A36 A38-A39 A59-A5C A5E A72-A74 A85-A8B A8D A8F-A91 A93-AA8 AAA-AB0 AB2-AB3 AB5-AB9 ABD AE0 B05-B0C B0F-B10 B13-B28 B2A-B30 B32-B33 B36-B39 B3D B5C-B5D B5F-B61 B85-B8A B8E-B90 B92-B95 B99-B9A B9C B9E-B9F BA3-BA4 BA8-BAA BAE-BB5 BB7-BB9 C05-C0C C0E-C10 C12-C28 C2A-C33 C35-C39 C60-C61 C85-C8C C8E-C90 C92-CA8 CAA-CB3 CB5-CB9 CDE CE0-CE1 D05-D0C D0E-D10 D12-D28 D2A-D39 D60-D61 E01-E2E E30 E32-E33 E40-E45 E81-E82 E84 E87-E88 E8A E8D E94-E97 E99-E9F EA1-EA3 EA5 EA7 EAA-EAB EAD-EAE EB0 EB2-EB3 EBD EC0-EC4 F40-F47 F49-F69 10A0-10C5 10D0-10F6 1100 1102-1103 1105-1107 1109 110B-110C 110E-1112 113C 113E 1140 114C 114E 1150 1154-1155 1159 115F-1161 1163 1165 1167 1169 116D-116E 1172-1173 1175 119E 11A8 11AB 11AE-11AF 11B7-11B8 11BA 11BC-11C2 11EB 11F0 11F9 1E00-1E9B 1EA0-1EF9 1F00-1F15 1F18-1F1D 1F20-1F45 1F48-1F4D 1F50-1F57 1F59 1F5B 1F5D 1F5F-1F7D 1F80-1FB4 1FB6-1FBC 1FBE 1FC2-1FC4 1FC6-1FCC 1FD0-1FD3 1FD6-1FDB 1FE0-1FEC 1FF2-1FF4 1FF6-1FFC 2126 212A-212B 212E 2180-2182 3007 3021-3029 3041-3094 30A1-30FA 3105-312C 4E00-9FA5 AC00-D7A3'
]

{ #category : 'data' }
XSUnicode class >> laterBlockTable [
	"The blocks of Unicode 4.0.0 that the table of the standard does not have. The standard encourages a program to know them. See THIRD-PARTY.md for the licence of the file Blocks.txt."

	^ 'GreekandCoptic 0370-03FF
	CyrillicSupplementary 0500-052F
	Tagalog 1700-171F
	Hanunoo 1720-173F
	Buhid 1740-175F
	Tagbanwa 1760-177F
	Limbu 1900-194F
	TaiLe 1950-197F
	KhmerSymbols 19E0-19FF
	PhoneticExtensions 1D00-1D7F
	CombiningDiacriticalMarksforSymbols 20D0-20FF
	MiscellaneousMathematicalSymbols-A 27C0-27EF
	SupplementalArrows-A 27F0-27FF
	SupplementalArrows-B 2900-297F
	MiscellaneousMathematicalSymbols-B 2980-29FF
	SupplementalMathematicalOperators 2A00-2AFF
	MiscellaneousSymbolsandArrows 2B00-2BFF
	KatakanaPhoneticExtensions 31F0-31FF
	YijingHexagramSymbols 4DC0-4DFF
	HighSurrogates D800-DB7F
	HighPrivateUseSurrogates DB80-DBFF
	LowSurrogates DC00-DFFF
	PrivateUseArea E000-F8FF
	VariationSelectors FE00-FE0F
	LinearBSyllabary 10000-1007F
	LinearBIdeograms 10080-100FF
	AegeanNumbers 10100-1013F
	OldItalic 10300-1032F
	Gothic 10330-1034F
	Ugaritic 10380-1039F
	Deseret 10400-1044F
	Shavian 10450-1047F
	Osmanya 10480-104AF
	CypriotSyllabary 10800-1083F
	ByzantineMusicalSymbols 1D000-1D0FF
	MusicalSymbols 1D100-1D1FF
	TaiXuanJingSymbols 1D300-1D35F
	MathematicalAlphanumericSymbols 1D400-1D7FF
	CJKUnifiedIdeographsExtensionB 20000-2A6DF
	CJKCompatibilityIdeographsSupplement 2F800-2FA1F
	Tags E0000-E007F
	VariationSelectorsSupplement E0100-E01EF
	SupplementaryPrivateUseArea-A F0000-FFFFF
	SupplementaryPrivateUseArea-B 100000-10FFFF'
]

{ #category : 'accessing' }
XSUnicode class >> nameCharacters [
	"The characters of \c, which can stand anywhere in a name."

	^ nameCharacters ifNil: [ nameCharacters := self initialNameCharacters union: (self readRanges: self otherNameRanges) ]
]

{ #category : 'data' }
XSUnicode class >> otherNameRanges [
	"The productions Digit, CombiningChar and Extender, dot and hyphen of XML 1.0, second edition, appendix B."

	^ '2D-2E 30-39 B7 2D0-2D1 300-345 360-361 387 483-486 591-5A1 5A3-5B9 5BB-5BD 5BF 5C1-5C2 5C4 640 64B-652 660-669 670 6D6-6E4 6E7-6E8 6EA-6ED 6F0-6F9 901-903 93C 93E-94D 951-954 962-963 966-96F 981-983 9BC 9BE-9C4 9C7-9C8 9CB-9CD 9D7 9E2-9E3 9E6-9EF A02 A3C A3E-A42 A47-A48 A4B-A4D A66-A71 A81-A83 ABC ABE-AC5 AC7-AC9 ACB-ACD AE6-AEF B01-B03 B3C B3E-B43 B47-B48 B4B-B4D B56-B57 B66-B6F B82-B83 BBE-BC2 BC6-BC8 BCA-BCD BD7 BE7-BEF C01-C03 C3E-C44 C46-C48 C4A-C4D C55-C56 C66-C6F C82-C83 CBE-CC4 CC6-CC8 CCA-CCD CD5-CD6 CE6-CEF D02-D03 D3E-D43 D46-D48 D4A-D4D D57 D66-D6F E31 E34-E3A E46-E4E E50-E59 EB1 EB4-EB9 EBB-EBC EC6 EC8-ECD ED0-ED9 F18-F19 F20-F29 F35 F37 F39 F3E-F3F F71-F84 F86-F8B F90-F95 F97 F99-FAD FB1-FB7 FB9 20D0-20DC 20E1 3005 302A-302F 3031-3035 3099-309A 309D-309E 30FC-30FE'
]

{ #category : 'private' }
XSUnicode class >> readBlocks [

	| result |
	result := Dictionary new.
	(self blockTable substrings , self laterBlockTable substrings) pairsDo: [ :block :ranges |
		result at: block put: (self readRanges: (ranges copyReplaceAll: ',' with: ' ')) ].
	^ result
]

{ #category : 'private' }
XSUnicode class >> readCategories [
	"Read the runs of the category table. Each one is a category and the number of characters in it, in hexadecimal. A missing number means 1."

	| ranges start result |
	ranges := Dictionary new.
	start := 0.
	self categoryRuns substrings do: [ :run |
			| length |
			length := run size = 2
				          ifTrue: [ 1 ]
				          ifFalse: [ Integer readFrom: (run allButFirst: 2) base: 16 ].
			(ranges at: (run first: 2) ifAbsentPut: [ OrderedCollection new ]) add: start -> (start + length - 1).
			start := start + length ].
	ranges removeKey: 'Cs'.
	result := ranges collect: [ :each | XSCharacterSet ranges: each ].
	(ranges keys groupedBy: [ :category | category first: 1 ]) keysAndValuesDo: [ :group :members |
		result at: group put: (XSCharacterSet unionAll: (members collect: [ :category | result at: category ])) ].
	^ result
]

{ #category : 'private' }
XSUnicode class >> readRanges: aString [
	"Read ranges of hexadecimal codes, such as 41-5A 5F."

	^ XSCharacterSet ranges: (aString substrings collect: [ :each |
				   | parts |
				   parts := (each substrings: '-') collect: [ :part | Integer readFrom: part base: 16 ].
				   parts first -> parts last ])
]

{ #category : 'class initialization' }
XSUnicode class >> reset [
	"Forget the tables, which are read again when needed."

	categories := blocks := nil
]
