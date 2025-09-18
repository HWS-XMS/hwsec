#! /bin/bash

if [[ -z "$1" ]]; then
	printf "$0 filename [-f]\n"
	printf "\t-f  Force overwriting an existing log file.\n"
	exit
fi
filename="./programmer-logs/`date +%Y-%m-%d`-$1.log"
if [[ -f "$filename" ]]; then
	echo "$filename already exists."
	if [ "$2" == "-f" ]; then
		echo "Overwriting!"
	else
		exit
	fi
fi

(./program_dut.py && ./test_dut.py) 2>&1 | tee "$filename"
