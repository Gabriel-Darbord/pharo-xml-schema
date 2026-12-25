#!/bin/sh
# Ask Xerces-J and xmllint about the documents, and print each one where the three answers differ.
# Usage: comparison/compare.sh DIRECTORY
# The directory comes from fetch.sh, and Pharo has written its answers there: (XSComparison in: 'DIRECTORY' asFileReference) run
set -eu

here=$(cd "$(dirname "$0")" && pwd)
cd "$1"
# The order of the names is the same for all three.
export LC_ALL=C

jars=jars/xercesImpl.jar:jars/xml-apis.jar
mkdir -p classes
javac -cp $jars -d classes "$here/Answers.java"

answers() {
	java -cp classes:$jars Answers "$1/schema.xsd" "$1/xerces.txt" "$1/documents" "$1/damaged"
	# A document that is not well-formed gets no line that says "validates" or "fails to validate".
	find "$1/documents" "$1/damaged" -name '*.xml' > "$1/names.txt"
	XML_CATALOG_FILES="$1/catalog.xml" xargs xmllint --nonet --noout --schema "$1/schema.xsd" < "$1/names.txt" > "$1/xmllint-output.txt" 2>&1 || true
	sed -n 's/ validates$//p' "$1/xmllint-output.txt" | sort > "$1/xmllint-valid.txt"
}

for set in */schema.xsd; do answers "${set%/*}" & done
wait

for set in */schema.xsd; do
	set=${set%/*}
	awk -F '\t' -v set="$set" '
		FILENAME ~ /xmllint-valid/ { xmllint[$1] = "valid"; next }
		FILENAME ~ /damages/ { damage[set "/damaged/" $1] = $2 " in " $3; next }
		FILENAME ~ /xerces/ { xerces[$2] = $1; reason[$2] = $3; next }
		{
			total++
			lint = ($2 in xmllint) ? "valid" : "invalid"
			if ($1 == "valid") valid++
			if ($1 == xerces[$2] && $1 == lint) next
			different++
			printf "%s (%s)\n\tPharo %s %s\n\tXerces %s %s\n\txmllint %s\n", $2, damage[$2], $1, $3, xerces[$2], reason[$2], lint
		}
		END { printf "%s: %d documents, %d valid, %d with different answers\n", set, total, valid, different }
	' "$set/xmllint-valid.txt" "$set/damages.txt" "$set/xerces.txt" "$set/pharo.txt"
done
