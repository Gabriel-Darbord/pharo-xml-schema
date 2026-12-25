#!/bin/sh
# Fetch the schemas, the documents and Xerces-J for the comparison.
# Usage: comparison/fetch.sh DIRECTORY
# Every source is pinned: by a commit, or by a checksum in checksums.txt.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
cd "$1"
mkdir -p downloads/parts jars maven/documents cyclonedx/documents office/documents

get() { [ -s "$2" ] || curl -sSfL --retry 3 -o "$2" "$1"; }

# Xerces-J
central=https://repo1.maven.org/maven2
get $central/xerces/xercesImpl/2.12.2/xercesImpl-2.12.2.jar jars/xercesImpl.jar
get $central/xml-apis/xml-apis/1.4.01/xml-apis-1.4.01.jar jars/xml-apis.jar

# Maven: the schema of project files, and project files of Maven Central.
get https://maven.apache.org/xsd/maven-4.0.0.xsd maven/schema.xsd
while read -r pom; do
	get "$central/$pom" "maven/documents/$(basename "$pom" .pom).xml"
done < "$here/poms.txt"

# CycloneDX: the schemas and the test documents of the project.
cyclonedx=349314a9d7671d7d2ca5b711a725f49a73979da6
get https://codeload.github.com/CycloneDX/specification/tar.gz/$cyclonedx downloads/cyclonedx.tar.gz
tar -xzf downloads/cyclonedx.tar.gz -C downloads
source=downloads/specification-$cyclonedx
cp "$source"/schema/*.xsd cyclonedx/
cp "$here/cyclonedx.xsd" cyclonedx/schema.xsd
cp "$here/cyclonedx-catalog.xml" cyclonedx/catalog.xml
for version in "$source"/tools/src/test/resources/1.*; do
	for document in "$version"/*.xml; do
		cp "$document" "cyclonedx/documents/$(basename "$version")-$(basename "$document")"
	done
done

# Office documents: the transitional schemas of ECMA-376, and the parts of files that Word, PowerPoint and Excel wrote.
get https://ecma-international.org/wp-content/uploads/ECMA-376-4_5th_edition_december_2016.zip downloads/ecma-376-4.zip
get https://www.w3.org/2001/xml.xsd office/xml.xsd
unzip -qo downloads/ecma-376-4.zip OfficeOpenXML-XMLSchema-Transitional.zip -d downloads
unzip -qo downloads/OfficeOpenXML-XMLSchema-Transitional.zip -d office
cp "$here/office.xsd" office/schema.xsd
while read -r file; do
	name=$(basename "$file")
	get "https://raw.githubusercontent.com/$file" "downloads/$name"
	unzip -qo "downloads/$name" 'word/*.xml' 'ppt/*.xml' 'xl/*.xml' 'docProps/app.xml' -d "downloads/parts/$name" 2>/dev/null || [ $? -eq 11 ]
	(cd "downloads/parts/$name" && find . -name '*.xml') | while read -r part; do
		cp "downloads/parts/$name/$part" "office/documents/$name-$(echo "${part#./}" | tr / -)"
	done
done < "$here/office-files.txt"

if command -v sha256sum >/dev/null; then sum='sha256sum'; else sum='shasum -a 256'; fi
$sum -c "$here/checksums.txt" >/dev/null || { echo "A download is not the expected one" >&2; exit 1; }
for set in maven cyclonedx office; do
	echo "$set: $(ls $set/documents | wc -l | tr -d ' ') documents"
done
