#!/bin/bash

DEFINE=$1

for F in F1 F2 F3 F4
do 
	echo "=== Execute VCS: (1)pattern: ${DEFINE}, (2)function: ${F} ==="
	vcs -f my_rtl_03.f -full64 -R +v2k -debug_access+all +maxdelays -negdelay +define+SDF+${DEFINE}+${F} +neg_tchk | tee rtl_syn_${F}.log
done
