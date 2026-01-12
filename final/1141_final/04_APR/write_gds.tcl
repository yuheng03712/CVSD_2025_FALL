setStreamOutMode -specifyViaName default -SEvianames false -virtualConnection false -uniquifyCellNamesPrefix false -snapToMGrid false -textSize 1 -version 3



streamOut bch.gds -mapFile library/streamOut.map \
-merge {library/gds/tsmc13gfsg_fram.gds} \
-stripes 1 \
-units 1000 \
-mode ALL
