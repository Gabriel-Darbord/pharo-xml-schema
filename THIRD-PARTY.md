# Data from other projects

## Unicode Character Database 4.0.0 and 6.0.0

The method `XSUnicode class >> #categoryRuns` holds the general category of every Unicode character. It is made from the file https://www.unicode.org/Public/4.0-Update/UnicodeData-4.0.0.txt (SHA-256 `77818a7e04c563a6a628e4f10be60323bf13f08e9fb208bffce11057b008ad7e`). The method `XSUnicode class >> #laterBlockTable` holds the names and the limits of the blocks. It is made from the file https://www.unicode.org/Public/4.0-Update/Blocks-4.0.0.txt (SHA-256 `9cc457320b30c411dada320d98a8a83b5db551225a598637473c851861e75496`).

For version 1.1, `XSUnicode6 class >> #categoryRuns` and `XSUnicode6 class >> #laterBlockTable` are made in the same way from the files of Unicode 6.0.0: https://www.unicode.org/Public/6.0.0/ucd/UnicodeData.txt (SHA-256 `90b45b777346bef027556f9c6cb3ea5d7d745bd60d6762855c08d8a22d34f771`) and https://www.unicode.org/Public/6.0.0/ucd/Blocks.txt (SHA-256 `bddae53925efebe265e170e9dfd34811a584e5f59d2b18e3d9f9c7f5c8eb9c08`).

All these files come under this licence:

```
UNICODE LICENSE V3

COPYRIGHT AND PERMISSION NOTICE

Copyright © 1991-2026 Unicode, Inc.

NOTICE TO USER: Carefully read the following legal agreement. BY
DOWNLOADING, INSTALLING, COPYING OR OTHERWISE USING DATA FILES, AND/OR
SOFTWARE, YOU UNEQUIVOCALLY ACCEPT, AND AGREE TO BE BOUND BY, ALL OF THE
TERMS AND CONDITIONS OF THIS AGREEMENT. IF YOU DO NOT AGREE, DO NOT
DOWNLOAD, INSTALL, COPY, DISTRIBUTE OR USE THE DATA FILES OR SOFTWARE.

Permission is hereby granted, free of charge, to any person obtaining a
copy of data files and any associated documentation (the "Data Files") or
software and any associated documentation (the "Software") to deal in the
Data Files or Software without restriction, including without limitation
the rights to use, copy, modify, merge, publish, distribute, and/or sell
copies of the Data Files or Software, and to permit persons to whom the
Data Files or Software are furnished to do so, provided that either (a)
this copyright and permission notice appear with all copies of the Data
Files or Software, or (b) this copyright and permission notice appear in
associated Documentation.

THE DATA FILES AND SOFTWARE ARE PROVIDED "AS IS", WITHOUT WARRANTY OF ANY
KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT OF
THIRD PARTY RIGHTS.

IN NO EVENT SHALL THE COPYRIGHT HOLDER OR HOLDERS INCLUDED IN THIS NOTICE
BE LIABLE FOR ANY CLAIM, OR ANY SPECIAL INDIRECT OR CONSEQUENTIAL DAMAGES,
OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS,
WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION,
ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THE DATA
FILES OR SOFTWARE.

Except as contained in this notice, the name of a copyright holder shall
not be used in advertising or otherwise to promote the sale, use or other
dealings in these Data Files or Software without prior written
authorization of the copyright holder.
```

## Tables of W3C recommendations

- `XSUnicode class >> #blockTable` holds the names and the limits of the Unicode blocks in appendix F.1 of [XML Schema Part 2: Datatypes Second Edition](https://www.w3.org/TR/2004/REC-xmlschema-2-20041028/).
- `XSUnicode class >> #initialNameRanges` and `XSUnicode class >> #otherNameRanges` hold the characters of names in appendix B of [XML 1.0 Second Edition](https://www.w3.org/TR/2000/REC-xml-20001006).
- `XSUnicode6 class >> #initialNameRanges` and `XSUnicode6 class >> #otherNameRanges` hold the characters of names in section 2.3 of [XML 1.0 Fifth Edition](https://www.w3.org/TR/2008/REC-xml-20081126/).
