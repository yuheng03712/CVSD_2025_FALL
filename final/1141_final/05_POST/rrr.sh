#!/bin/bash

set -e   # 若有錯誤立即停止
CYCLE=4

# ============================================================
# 所有要跑的 PATTERN
# ============================================================
PATTERNS=(
  # 原始 pattern
  100 200 300
  101 201 301
  102 202 302
  400 401 402
  500 501 502
  600 601 602
  700 800 900

  # 新增 test_patterns/hard_decision
  1100 1101 1102 1103 1104 1105 1106 1107 1108 1109
  1200 1201 1202 1203 1204
  1300 1301 1302 1303 1304

  # 新增 test_patterns/soft_decision
  2100 2101 2102 2103 2104 2105 2106 2107 2108 2109
  2200 2201 2202 2203 2204 2205 2206 2207 2208 2209
  2300 2301 2302 2303 2304 2305 2306 2307 2308 2309
)

# ============================================================
# 執行模擬
# ============================================================
echo "======== BCH RTL Simulation Start ========"
rm -f all_result.txt
for P in "${PATTERNS[@]}"; do
    echo "------------------------------------------"
    echo "[ RUN ] PATTERN = $P"

    vcs -f rtl.f \
        -pvalue+CYCLE=$CYCLE \
        -pvalue+PATTERN=$P \
        -full64 -R \
        -debug_access+all \
        +define+SDF_POST \
        +v2k +maxdelays -negdelay +neg_tchk

    echo "[ DONE ] PATTERN $P completed"
done

echo "======== All Patterns Finished =========="
