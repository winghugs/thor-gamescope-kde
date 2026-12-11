#!/bin/bash
if [ -f "./arraylist" ]; then
		rm "./arraylist"
fi


if [ -f "./filelist" ]; then
		rm "./filelist"
fi

find . -type f -print | grep -v git | grep -v install | grep -v READ | grep -v prep.sh | grep -v filelist | grep -v arraylist | sed 's/\.\///' >> "./filelist"

echo "FILE_MAPPINGS=(" > "./arraylist"

while read -r file; do
		if [[ "$file" == *etc* ]]; then
			FULLARRAY="$file\|/$file"
		else
			FULLARRAY="$file|\$HOME/.$file"
		fi
		echo "\"$FULLARRAY\"" >> "./arraylist"
done < "./filelist"

echo ")" >> "./arraylist"

rm "./filelist"

