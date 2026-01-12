#!/bin/bash

#read -p "pattern number: " DEFINE

DEFINE=$1


for F in F1 F2 F3 F4
do
	echo "=== Execute VCS: (1)pattern: ${DEFINE}, (2)function: ${F} ==="
	vcs -f my_rtl_01.f -full64 -R +v2k -sverilog -v2005 \
	-debug_access+all +notimingcheck +define+${DEFINE}+${F} \
	| tee rtl_${F}.log
done
