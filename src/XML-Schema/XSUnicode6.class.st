"
I am the tables of Unicode 6.0.0, which the regular expressions of XML Schema 1.1 use. Names follow the fifth edition of XML 1.0.
	(XSUnicode6 blockNamed: 'Cherokee') includesCode: 16r13A0. ""true""
"
Class {
	#name : 'XSUnicode6',
	#superclass : 'XSUnicode',
	#category : 'XML-Schema-Regex',
	#package : 'XML-Schema',
	#tag : 'Regex'
}

{ #category : 'data' }
XSUnicode6 class >> categoryRuns [
	"The general categories of all code points in order, after the file UnicodeData.txt of Unicode 6.0.0. See THIRD-PARTY.md for its licence."

	^ 'Cc20 Zs Po3 Sc Po3 Ps Pe Po Sm Po Pd Po2 NdA Po2 Sm3 Po2 Lu1A Ps Po Pe Sk Pc Sk Ll1A Ps Sm Pe Sm Cc21 Zs Po Sc4 So2 Sk So Ll Pi Sm Cf So Sk So Sm No2 Sk Ll So Po Sk No Ll Pf No3 Po Lu17 Sm Lu7 Ll18 Sm Ll8 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu2 Ll Lu Ll Lu Ll3 Lu2 Ll Lu Ll Lu2 Ll Lu3 Ll2 Lu4 Ll Lu2 Ll Lu3 Ll3 Lu2 Ll Lu2 Ll Lu Ll Lu Ll Lu2 Ll Lu Ll2 Lu Ll Lu2 Ll Lu3 Ll Lu Ll Lu2 Ll2 Lo Lu Ll3 Lo4 Lu Lt Ll Lu Lt Ll Lu Lt Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 Lu Lt Ll Lu Ll Lu3 Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll7 Lu2 Ll Lu2 Ll2 Lu Ll Lu4 Ll Lu Ll Lu Ll Lu Ll Lu Ll45 Lo Ll1B Lm12 Sk4 LmC SkE Lm5 Sk7 Lm Sk Lm Sk11 Mn70 Lu Ll Lu Ll Lm Sk Lu Ll Cn2 Lm Ll3 Po Cn5 Sk2 Lu Po Lu3 Cn Lu Cn Lu2 Ll Lu11 Cn Lu9 Ll23 Lu Ll2 Lu3 Ll3 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll5 Lu Ll Sm Lu Ll Lu2 Ll2 Lu33 Ll30 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll So Mn5 Me2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu2 Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Cn9 Lu26 Cn2 Lm Po6 Cn Ll27 Cn Po Pd Cn6 Mn2D Pd Mn Po Mn2 Po Mn2 Po Mn Cn8 Lo1B Cn5 Lo3 Po2 CnB Cf4 Cn2 Sm3 Po2 Sc Po2 So2 MnB Po Cn2 Po2 Lo20 Lm LoA Mn15 NdA Po4 Lo2 Mn Lo63 Po Lo Mn7 Cf So Mn6 Lm2 Mn2 So Mn4 Lo2 NdA Lo3 So2 Lo PoE Cn Cf Lo Mn Lo1E Mn1B Cn2 Lo59 MnB Lo CnE NdA Lo21 Mn9 Lm2 So Po3 Lm Cn5 Lo16 Mn4 Lm Mn9 Lm Mn3 Lm Mn5 Cn2 PoF Cn Lo19 Mn3 Cn2 Po CnA1 Mn3 Mc Lo36 Mn Mc Mn Lo Mc3 Mn8 Mc4 Mn Mc2 Lo Mn7 LoA Mn2 Po2 NdA Po Lm Lo6 Cn Lo7 Cn Mn Mc2 Cn Lo8 Cn2 Lo2 Cn2 Lo16 Cn Lo7 Cn Lo Cn3 Lo4 Cn2 Mn Lo Mc3 Mn4 Cn2 Mc2 Cn2 Mc2 Mn Lo Cn8 Mc Cn4 Lo2 Cn Lo3 Mn2 Cn2 NdA Lo2 Sc2 No6 So Sc Cn5 Mn2 Mc Cn Lo6 Cn4 Lo2 Cn2 Lo16 Cn Lo7 Cn Lo2 Cn Lo2 Cn Lo2 Cn2 Mn Cn Mc3 Mn2 Cn4 Mn2 Cn2 Mn3 Cn3 Mn Cn7 Lo4 Cn Lo Cn7 NdA Mn2 Lo3 Mn CnB Mn2 Mc Cn Lo9 Cn Lo3 Cn Lo16 Cn Lo7 Cn Lo2 Cn Lo5 Cn2 Mn Lo Mc3 Mn5 Cn Mn2 Mc Cn Mc2 Mn Cn2 Lo CnF Lo2 Mn2 Cn2 NdA Cn Sc CnF Mn Mc2 Cn Lo8 Cn2 Lo2 Cn2 Lo16 Cn Lo7 Cn Lo2 Cn Lo5 Cn2 Mn Lo Mc Mn Mc Mn4 Cn2 Mc2 Cn2 Mc2 Mn Cn8 Mn Mc Cn4 Lo2 Cn Lo3 Mn2 Cn2 NdA So Lo No6 CnA Mn Lo Cn Lo6 Cn3 Lo3 Cn Lo4 Cn3 Lo2 Cn Lo Cn Lo2 Cn3 Lo2 Cn3 Lo3 Cn3 LoC Cn4 Mc2 Mn Mc2 Cn3 Mc3 Cn Mc3 Mn Cn2 Lo Cn6 Mc CnE NdA No3 So6 Sc So Cn6 Mc3 Cn Lo8 Cn Lo3 Cn Lo17 Cn LoA Cn Lo5 Cn3 Lo Mn3 Mc4 Cn Mn3 Cn Mn4 Cn7 Mn2 Cn Lo2 Cn6 Lo2 Mn2 Cn2 NdA Cn8 No7 So Cn2 Mc2 Cn Lo8 Cn Lo3 Cn Lo17 Cn LoA Cn Lo5 Cn2 Mn Lo Mc Mn Mc5 Cn Mn Mc2 Cn Mc2 Mn2 Cn7 Mc2 Cn7 Lo Cn Lo2 Mn2 Cn2 NdA Cn Lo2 CnF Mc2 Cn Lo8 Cn Lo3 Cn Lo29 Cn2 Lo Mc3 Mn4 Cn Mc3 Cn Mc3 Mn Lo Cn8 Mc Cn8 Lo2 Mn2 Cn2 NdA No6 Cn3 So Lo6 Cn2 Mc2 Cn Lo12 Cn3 Lo18 Cn Lo9 Cn Lo Cn2 Lo7 Cn3 Mn Cn4 Mc3 Mn3 Cn Mn Cn Mc8 Cn12 Mc2 Po CnC Lo30 Mn Lo2 Mn7 Cn4 Sc Lo6 Lm Mn8 Po NdA Po2 Cn25 Lo2 Cn Lo Cn2 Lo2 Cn Lo Cn2 Lo Cn6 Lo4 Cn Lo7 Cn Lo3 Cn Lo Cn Lo Cn2 Lo2 Cn Lo4 Mn Lo2 Mn6 Cn Mn2 Lo Cn2 Lo5 Cn Lm Cn Mn6 Cn2 NdA Cn2 Lo2 Cn22 Lo So3 PoF So5 Mn2 So6 NdA NoA So Mn So Mn So Mn Ps Pe Ps Pe Mc2 Lo8 Cn Lo24 Cn4 MnE Mc Mn5 Po Mn2 Lo5 MnB Cn Mn24 Cn So8 Mn So6 Cn So2 Po5 So4 Po2 Cn25 Lo2B Mc2 Mn4 Mc Mn6 Mc Mn2 Mc2 Mn2 Lo NdA Po6 Lo6 Mc2 Mn2 Lo4 Mn3 Lo Mc3 Lo2 Mc7 Lo3 Mn4 LoD Mn Mc2 Mn2 Mc6 Mn Lo Mc NdA Mc3 Mn So2 Lu26 CnA Lo2B Po Lm Cn3 Lo149 Cn Lo4 Cn2 Lo7 Cn Lo Cn Lo4 Cn2 Lo29 Cn Lo4 Cn2 Lo21 Cn Lo4 Cn2 Lo7 Cn Lo Cn Lo4 Cn2 LoF Cn Lo39 Cn Lo4 Cn2 Lo43 Cn2 Mn3 So Po8 No14 Cn3 Lo10 SoA Cn6 Lo55 CnB Pd Lo26C Po2 Lo11 Zs Lo1A Ps Pe Cn3 Lo4B Po3 Nl3 CnF LoD Cn Lo4 Mn3 CnB Lo12 Mn3 Po2 Cn9 Lo12 Mn2 CnC LoD Cn Lo3 Cn Mn2 CnC Lo34 Cf2 Mc Mn7 Mc8 Mn Mc2 MnB Po3 Lm Po3 Sc Lo Mn Cn2 NdA Cn6 NoA Cn6 Po6 Pd Po4 Mn3 Zs Cn NdA Cn6 Lo23 Lm Lo34 Cn8 Lo29 Mn Lo Cn5 Lo46 CnA Lo1D Cn3 Mn3 Mc4 Mn2 Mc3 Cn4 Mc2 Mn Mc6 Mn3 Cn4 So Cn3 Po2 NdA Lo1E Cn2 Lo5 CnB Lo2C Cn4 Mc11 Lo7 Mc2 Cn6 NdA No Cn3 So22 Lo17 Mn2 Mc3 Cn2 Po2 Lo35 Mc Mn Mc Mn7 Cn Mn Mc Mn Mc2 Mn8 Mc6 MnA Cn2 Mn NdA Cn6 NdA Cn6 Po7 Lm Po6 Cn52 Mn4 Mc Lo2F Mn Mc Mn5 Mc Mn Mc5 Mn Mc2 Lo7 Cn4 NdA Po7 SoA Mn9 So9 Cn3 Mn2 Mc Lo1E Mc Mn4 Mc2 Mn2 Mc Cn3 Lo2 NdA Cn6 Lo26 Mn Mc Mn2 Mc3 Mn Mc Mn3 Mc2 Cn8 Po4 Lo24 Mc8 Mn8 Mc2 Mn2 Cn3 Po5 NdA Cn3 Lo3 NdA Lo1E Lm6 Po2 Cn50 Mn3 Po MnD Mc Mn7 Lo4 Mn Lo4 Mc CnD Ll2C Lm36 Ll16 Lm Ll22 Lm25 Mn27 Cn15 Mn4 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll9 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll9 Lu8 Ll6 Cn2 Lu6 Cn2 Ll8 Lu8 Ll8 Lu8 Ll6 Cn2 Lu6 Cn2 Ll8 Cn Lu Cn Lu Cn Lu Cn Lu Ll8 Lu8 LlE Cn2 Ll8 Lt8 Ll8 Lt8 Ll8 Lt8 Ll5 Cn Ll2 Lu4 Lt Sk Ll Sk3 Ll3 Cn Ll2 Lu4 Lt Sk3 Ll4 Cn2 Ll2 Lu4 Cn Sk3 Ll8 Lu5 Sk3 Cn2 Ll3 Cn Ll2 Lu4 Lt Sk2 Cn ZsB Cf5 Pd6 Po2 Pi Pf Ps Pi2 Pf Ps Pi Po8 Zl Zp Cf5 Zs Po9 Pi Pf Po4 Pc2 Po3 Sm Ps Pe PoB Sm Po Pc PoA Zs Cf5 Cn5 Cf6 No Lm Cn2 No6 Sm3 Ps Pe Lm NoA Sm3 Ps Pe Cn LmD Cn3 Sc1A Cn16 MnD Me4 Mn Me3 MnC CnF So2 Lu So4 Lu So2 Ll Lu3 Ll2 Lu3 Ll So Lu So2 Sm Lu5 So6 Lu So Lu So Lu So Lu4 So Ll Lu4 Ll Lo4 Ll So2 Ll2 Lu2 Sm5 Lu Ll4 So Sm So2 Ll So No10 Nl23 Lu Ll Nl4 No Cn6 Sm5 So5 Sm2 So4 Sm So2 Sm So2 Sm So7 Sm So1F Sm2 So2 Sm So Sm So1F Sm10C So8 Sm4 So14 Sm2 So7 Ps Pe So51 Sm So1E Sm19 So28 Sm6 So12 CnC So27 Cn19 SoB Cn15 No3C So4E No16 SoB7 Sm So9 Sm So36 Sm8 So6F Sm So90 Cn So67 Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe No1E So2C Sm5 Ps Pe Sm4 Cn Sm Cn Sm18 Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Sm10 So100 Sm83 Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Sm3F Ps Pe Ps Pe Sm20 Ps Pe Sm102 So30 Sm15 So2 Sm6 Cn3 SoA CnA6 Lu2F Cn Ll2F Cn Lu Ll Lu3 Ll2 Lu Ll Lu Ll Lu Ll Lu4 Ll Lu Ll2 Lu Ll7 Lm Lu3 Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll2 So6 Lu Ll Lu Ll Mn3 Cn7 Po4 No Po2 Ll26 CnA Lo36 Cn9 Lm Po CnE Mn Lo17 Cn9 Lo7 Cn Lo7 Cn Lo7 Cn Lo7 Cn Lo7 Cn Lo7 Cn Lo7 Cn Lo7 Cn Mn20 Po2 Pi Pf Pi Pf Po3 Pi Pf Po Pi Pf Po9 Pd Po2 Pd Po Pi Pf Po2 Pi Pf Ps Pe Ps Pe Ps Pe Ps Pe Po5 Lm Po2 Cn4E So1A Cn So59 CnC SoD6 Cn1A SoC Cn4 Zs Po3 So Lm Lo Nl Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe So2 Ps Pe Ps Pe Ps Pe Ps Pe Pd Ps Pe2 So Nl9 Mn6 Pd Lm5 So2 Nl3 Lm Lo Po So2 Cn Lo56 Cn2 Mn2 Sk2 Lm2 Lo Pd Lo5A Po Lm3 Lo Cn5 Lo29 Cn3 Lo5E Cn So2 No4 SoA Lo1B Cn5 So24 CnC Lo10 So1F Cn NoA So27 NoF So20 NoA So27 NoF So3F Cn So100 Lo19B6 CnA So40 Lo51CC Cn34 Lo15 Lm Lo477 Cn3 So37 Cn9 Lo28 Lm6 Po2 Lo10C Lm Po3 Lo10 NdA Lo2 Cn14 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lo Mn Me3 Po Cn8 Mn2 Po Lm Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Cn8 Lo46 NlA Mn2 Po6 Cn8 Sk17 Lm9 Sk2 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll3 Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Lm Ll8 Lu Ll Lu Ll Lu2 Ll Lu Ll Lu Ll Lu Ll Lu Ll Lm Sk2 Lu Ll Lu Ll Cn Lu Ll CnE Lu Ll Lu Ll Lu Ll Lu Ll Lu Ll Cn50 Ll Lo7 Mn Lo3 Mn Lo4 Mn Lo17 Mc2 Mn2 Mc So4 Cn4 No6 So2 Sc So Cn6 Lo34 Po4 Cn8 Mc2 Lo32 Mc10 Mn Cn9 Po2 NdA Cn6 Mn12 Lo6 Po3 Lo Cn4 NdA Lo1C Mn8 Po2 Lo17 MnB Mc2 CnB Po Lo1D Cn3 Mn3 Mc Lo2F Mn Mc2 Mn4 Mc2 Mn Mc4 PoD Cn Lm NdA Cn4 Po2 Cn20 Lo29 Mn6 Mc2 Mn2 Mc2 Mn2 Cn9 Lo3 Mn Lo8 Mn Mc Cn2 NdA Cn2 Po4 Lo10 Lm Lo6 So3 Lo Mc Cn4 Lo30 Mn Lo Mn3 Lo2 Mn2 Lo5 Mn2 Lo Mn Lo Cn18 Lo2 Lm Po2 Cn21 Lo6 Cn2 Lo6 Cn2 Lo6 Cn9 Lo7 Cn Lo7 Cn91 Lo23 Mc2 Mn Mc2 Mn Mc2 Po Mc Mn Cn2 NdA Cn6 Lo2BA4 CnC Lo17 Cn4 Lo31 Cn4 Cs800 Co1900 Lo12E Cn2 Lo3E Cn2 Lo6A Cn26 Ll7 CnC Ll5 Cn5 Lo Mn LoA Sm LoD Cn Lo5 Cn Lo Cn Lo2 Cn Lo2 Cn Lo6C Sk10 Cn11 Lo16B Ps Pe Cn10 Lo40 Cn2 Lo36 Cn28 LoC Sc So Cn2 Mn10 Po7 Ps Pe Po Cn6 Mn7 Cn9 Po Pd2 Pc2 Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Ps Pe Po2 Ps Pe Po4 Pc3 Po3 Cn Po4 Pd Ps Pe Ps Pe Ps Pe Po3 Sm Pd Sm3 Cn Po Sc Po2 Cn4 Lo5 Cn Lo87 Cn2 Cf Cn Po3 Sc Po3 Ps Pe Po Sm Po Pd Po2 NdA Po2 Sm3 Po2 Lu1A Ps Po Pe Sk Pc Sk Ll1A Ps Sm Pe Sm Ps Pe Po Ps Pe Po2 LoA Lm Lo2D Lm2 Lo1F Cn3 Lo6 Cn2 Lo6 Cn2 Lo6 Cn2 Lo3 Cn3 Sc2 Sm Sk So Sc2 Cn So Sm4 So2 CnA Cf3 So2 Cn2 LoC Cn Lo1A Cn Lo13 Cn Lo2 Cn LoF Cn2 LoE Cn22 Lo7B Cn5 Po2 So Cn4 No2D Cn3 So9 Nl35 No4 So11 No Cn5 SoC Cn34 So2D Mn Cn82 Lo1D Cn3 Lo31 Cn2F Lo1F Cn No4 CnC Lo11 Nl Lo8 Nl Cn35 Lo1E Cn Po Lo24 Cn4 Lo8 Po Nl5 Cn2A Lu28 Ll28 Lo4E Cn2 NdA Cn356 Lo6 Cn2 Lo Cn Lo2C Cn Lo2 Cn3 Lo Cn2 Lo17 Cn Po No8 CnA0 Lo16 No6 Cn3 Po Lo1A Cn5 Po CnC0 Lo Mn3 Cn Mn2 Cn5 Mn4 Lo4 Cn Lo3 Cn Lo1B Cn4 Mn3 Cn4 Mn No8 Cn8 Po9 Cn7 Lo1D No2 Po Cn80 Lo36 Cn3 Po7 Lo16 Cn2 No8 Lo13 Cn5 No8 Cn80 Lo49 Cn217 No1F Cn181 Mc Mn Mc Lo35 MnF Po7 Cn4 No14 NdA Cn10 Mn2 Mc Lo2D Mc3 Mn4 Mc2 Mn2 Po2 Cf Po4 CnF3E Lo36F Cn91 Nl63 CnD Po4 CnB8C Lo42F Cn33D1 Lo239 Cn45C7 Lo2 Cn1FFE SoF6 CnA So27 Cn2 So3C Mc2 Mn3 So3 Mc6 Cf8 Mn8 So2 Mn7 So1E Mn4 So30 Cn22 So42 Mn3 So CnBA So57 Cn9 No12 Cn8E Lu1A Ll1A Lu1A Ll7 Cn Ll12 Lu1A Ll1A Lu Cn Lu2 Cn2 Lu Cn2 Lu2 Cn2 Lu4 Cn Lu8 Ll4 Cn Ll Cn Ll7 Cn LlB Lu1A Ll1A Lu2 Cn Lu4 Cn2 Lu8 Cn Lu7 Cn Ll1A Lu2 Cn Lu4 Cn Lu5 Cn Lu Cn3 Lu7 Cn Ll1A Lu1A Ll1A Lu1A Ll1A Lu1A Ll1A Lu1A Ll1A Lu1A Ll1A Lu1A Ll1C Cn2 Lu19 Sm Ll19 Sm Ll6 Lu19 Sm Ll19 Sm Ll6 Lu19 Sm Ll19 Sm Ll6 Lu19 Sm Ll19 Sm Ll6 Lu19 Sm Ll19 Sm Ll6 Lu Ll Cn2 Nd32 Cn1800 So2C Cn4 So64 CnC SoF Cn2 SoE Cn2 SoF Cn SoF Cn20 NoB Cn5 So1F Cn So3A Cn6 So2B Cn4B So1D CnD So2B Cn5 So9 Cn7 So2 CnAE So21 CnF So6 Cn So46 Cn3 So14 CnC So25 Cn So5 Cn15 So11 CnF So3F Cn So Cn SoB6 Cn So4 Cn3 So3E Cn12 So18 Cn93 So5 Cn So10 Cn So3 Cn So Cn So Cn So Cn So3 Cn So6 Cn2 So4 Cn So Cn2 So4 Cn SoC Cn4 SoB Cn30 So46 Cn3A So74 Cn88C LoA6D7 Cn29 Lo1035 CnB LoDE Cn3FE2 Lo21E CnB05E3 Cf Cn1E Cf60 Cn80 MnF0 CnFE10 CoFFFE Cn2 CoFFFE Cn2'
]

{ #category : 'data' }
XSUnicode6 class >> initialNameRanges [
	"The production NameStartChar of XML 1.0, fifth edition."

	^ '3A 41-5A 5F 61-7A C0-D6 D8-F6 F8-2FF 370-37D 37F-1FFF 200C-200D 2070-218F 2C00-2FEF 3001-D7FF F900-FDCF FDF0-FFFD 10000-EFFFF'
]

{ #category : 'data' }
XSUnicode6 class >> laterBlockTable [
	"The blocks of Unicode 6.0.0. The names of older versions stay known, as the standard allows. See THIRD-PARTY.md for the licence of the file Blocks.txt."

	^ super laterBlockTable , ' ' , 'BasicLatin 0000-007F
	Latin-1Supplement 0080-00FF
	LatinExtended-A 0100-017F
	LatinExtended-B 0180-024F
	IPAExtensions 0250-02AF
	SpacingModifierLetters 02B0-02FF
	CombiningDiacriticalMarks 0300-036F
	GreekandCoptic 0370-03FF
	Cyrillic 0400-04FF
	CyrillicSupplement 0500-052F
	Armenian 0530-058F
	Hebrew 0590-05FF
	Arabic 0600-06FF
	Syriac 0700-074F
	ArabicSupplement 0750-077F
	Thaana 0780-07BF
	NKo 07C0-07FF
	Samaritan 0800-083F
	Mandaic 0840-085F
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
	EthiopicSupplement 1380-139F
	Cherokee 13A0-13FF
	UnifiedCanadianAboriginalSyllabics 1400-167F
	Ogham 1680-169F
	Runic 16A0-16FF
	Tagalog 1700-171F
	Hanunoo 1720-173F
	Buhid 1740-175F
	Tagbanwa 1760-177F
	Khmer 1780-17FF
	Mongolian 1800-18AF
	UnifiedCanadianAboriginalSyllabicsExtended 18B0-18FF
	Limbu 1900-194F
	TaiLe 1950-197F
	NewTaiLue 1980-19DF
	KhmerSymbols 19E0-19FF
	Buginese 1A00-1A1F
	TaiTham 1A20-1AAF
	Balinese 1B00-1B7F
	Sundanese 1B80-1BBF
	Batak 1BC0-1BFF
	Lepcha 1C00-1C4F
	OlChiki 1C50-1C7F
	VedicExtensions 1CD0-1CFF
	PhoneticExtensions 1D00-1D7F
	PhoneticExtensionsSupplement 1D80-1DBF
	CombiningDiacriticalMarksSupplement 1DC0-1DFF
	LatinExtendedAdditional 1E00-1EFF
	GreekExtended 1F00-1FFF
	GeneralPunctuation 2000-206F
	SuperscriptsandSubscripts 2070-209F
	CurrencySymbols 20A0-20CF
	CombiningDiacriticalMarksforSymbols 20D0-20FF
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
	MiscellaneousMathematicalSymbols-A 27C0-27EF
	SupplementalArrows-A 27F0-27FF
	BraillePatterns 2800-28FF
	SupplementalArrows-B 2900-297F
	MiscellaneousMathematicalSymbols-B 2980-29FF
	SupplementalMathematicalOperators 2A00-2AFF
	MiscellaneousSymbolsandArrows 2B00-2BFF
	Glagolitic 2C00-2C5F
	LatinExtended-C 2C60-2C7F
	Coptic 2C80-2CFF
	GeorgianSupplement 2D00-2D2F
	Tifinagh 2D30-2D7F
	EthiopicExtended 2D80-2DDF
	CyrillicExtended-A 2DE0-2DFF
	SupplementalPunctuation 2E00-2E7F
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
	CJKStrokes 31C0-31EF
	KatakanaPhoneticExtensions 31F0-31FF
	EnclosedCJKLettersandMonths 3200-32FF
	CJKCompatibility 3300-33FF
	CJKUnifiedIdeographsExtensionA 3400-4DBF
	YijingHexagramSymbols 4DC0-4DFF
	CJKUnifiedIdeographs 4E00-9FFF
	YiSyllables A000-A48F
	YiRadicals A490-A4CF
	Lisu A4D0-A4FF
	Vai A500-A63F
	CyrillicExtended-B A640-A69F
	Bamum A6A0-A6FF
	ModifierToneLetters A700-A71F
	LatinExtended-D A720-A7FF
	SylotiNagri A800-A82F
	CommonIndicNumberForms A830-A83F
	Phags-pa A840-A87F
	Saurashtra A880-A8DF
	DevanagariExtended A8E0-A8FF
	KayahLi A900-A92F
	Rejang A930-A95F
	HangulJamoExtended-A A960-A97F
	Javanese A980-A9DF
	Cham AA00-AA5F
	MyanmarExtended-A AA60-AA7F
	TaiViet AA80-AADF
	EthiopicExtended-A AB00-AB2F
	MeeteiMayek ABC0-ABFF
	HangulSyllables AC00-D7AF
	HangulJamoExtended-B D7B0-D7FF
	HighSurrogates D800-DB7F
	HighPrivateUseSurrogates DB80-DBFF
	LowSurrogates DC00-DFFF
	PrivateUseArea E000-F8FF
	CJKCompatibilityIdeographs F900-FAFF
	AlphabeticPresentationForms FB00-FB4F
	ArabicPresentationForms-A FB50-FDFF
	VariationSelectors FE00-FE0F
	VerticalForms FE10-FE1F
	CombiningHalfMarks FE20-FE2F
	CJKCompatibilityForms FE30-FE4F
	SmallFormVariants FE50-FE6F
	ArabicPresentationForms-B FE70-FEFF
	HalfwidthandFullwidthForms FF00-FFEF
	Specials FFF0-FFFF
	LinearBSyllabary 10000-1007F
	LinearBIdeograms 10080-100FF
	AegeanNumbers 10100-1013F
	AncientGreekNumbers 10140-1018F
	AncientSymbols 10190-101CF
	PhaistosDisc 101D0-101FF
	Lycian 10280-1029F
	Carian 102A0-102DF
	OldItalic 10300-1032F
	Gothic 10330-1034F
	Ugaritic 10380-1039F
	OldPersian 103A0-103DF
	Deseret 10400-1044F
	Shavian 10450-1047F
	Osmanya 10480-104AF
	CypriotSyllabary 10800-1083F
	ImperialAramaic 10840-1085F
	Phoenician 10900-1091F
	Lydian 10920-1093F
	Kharoshthi 10A00-10A5F
	OldSouthArabian 10A60-10A7F
	Avestan 10B00-10B3F
	InscriptionalParthian 10B40-10B5F
	InscriptionalPahlavi 10B60-10B7F
	OldTurkic 10C00-10C4F
	RumiNumeralSymbols 10E60-10E7F
	Brahmi 11000-1107F
	Kaithi 11080-110CF
	Cuneiform 12000-123FF
	CuneiformNumbersandPunctuation 12400-1247F
	EgyptianHieroglyphs 13000-1342F
	BamumSupplement 16800-16A3F
	KanaSupplement 1B000-1B0FF
	ByzantineMusicalSymbols 1D000-1D0FF
	MusicalSymbols 1D100-1D1FF
	AncientGreekMusicalNotation 1D200-1D24F
	TaiXuanJingSymbols 1D300-1D35F
	CountingRodNumerals 1D360-1D37F
	MathematicalAlphanumericSymbols 1D400-1D7FF
	MahjongTiles 1F000-1F02F
	DominoTiles 1F030-1F09F
	PlayingCards 1F0A0-1F0FF
	EnclosedAlphanumericSupplement 1F100-1F1FF
	EnclosedIdeographicSupplement 1F200-1F2FF
	MiscellaneousSymbolsAndPictographs 1F300-1F5FF
	Emoticons 1F600-1F64F
	TransportAndMapSymbols 1F680-1F6FF
	AlchemicalSymbols 1F700-1F77F
	CJKUnifiedIdeographsExtensionB 20000-2A6DF
	CJKUnifiedIdeographsExtensionC 2A700-2B73F
	CJKUnifiedIdeographsExtensionD 2B740-2B81F
	CJKCompatibilityIdeographsSupplement 2F800-2FA1F
	Tags E0000-E007F
	VariationSelectorsSupplement E0100-E01EF
	SupplementaryPrivateUseArea-A F0000-FFFFF
	SupplementaryPrivateUseArea-B 100000-10FFFF'
]

{ #category : 'data' }
XSUnicode6 class >> otherNameRanges [
	"What the production NameChar of XML 1.0, fifth edition, adds to NameStartChar."

	^ '2D-2E 30-39 B7 300-36F 203F-2040'
]
