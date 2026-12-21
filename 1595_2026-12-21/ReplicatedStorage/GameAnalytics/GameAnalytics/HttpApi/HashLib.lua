local Base64 = require(script.Base64)
local band = bit32.band
local bor = bit32.bor
local bxor = bit32.bxor
local lshift = bit32.lshift
local rshift = bit32.rshift
local lrotate = bit32.lrotate
local rrotate = bit32.rrotate
local t1 = {}
local t2 = {}
local t3 = {}
local t4 = {}
local t5 = {}
local t6 = {}
local t7 = {
    [224] = {},
    [256] = t4
}
local t8 = {
    [384] = {},
    [512] = t3
}
local t9 = {
    [384] = {},
    [512] = t4
}
local t10 = {}
local t11 = { 1732584193, 4023233417, 2562383102, 271733878, 3285377520 }
local t12 = { 0, 0, 0, 0, 0, 0, 0, 0, 28, 25, 26, 27, 0, 0, 10, 9, 11, 12, 0, 15, 16, 17, 18, 0, 20, 22, 23, 21 }
local t13 = {}

local function sha256_feed_64(p1, p2, n5, p3)
    local v2 = p1[1]
    local v3 = p1[2]
    local v4 = p1[3]
    local v5 = p1[4]
    local v6 = p1[5]
    local v7 = p1[6]
    local v8 = p1[7]
    local v9 = p1[8]

    for i = n5, n5 + p3 - 1, 64 do
        local v10 = i

        for j = 1, 16 do
            v10 += 4

            local v18, v19, v20, v21 = string.byte(p2, v10 - 3, v10)

            t13[j] = ((v18 * 256 + v19) * 256 + v20) * 256 + v21
        end

        for j = 17, 64 do
            local v22 = t13[j - 15]
            local v23 = t13[j - 2]

            t13[j] = bxor(rrotate(v22, 7), lrotate(v22, 14), (rshift(v22, 3))) + bxor(
                lrotate(v23, 15),
                lrotate(v23, 13),
                (rshift(v23, 10))
            ) + t13[j - 7] + t13[j - 16]
        end

        local current = v2
        local v11 = v3
        local v12 = v4
        local v13 = v5
        local v14 = v6
        local v15 = v7
        local v16 = v8
        local v17 = v9

        for j = 1, 64 do
            local v24 = bxor(rrotate(v14, 6), rrotate(v14, 11), (lrotate(v14, 7))) + band(v14, v15) + band(-1 - v14, v16) + v17 + t2[j] + t13[j]

            v17 = v16
            v16 = v15
            v15 = v14
            v14 = v24 + v13
            v13 = v12
            v12 = v11
            v11 = current
            current = v24 + band(v13, v12) + band(current, (bxor(v13, v12))) + bxor(
                rrotate(current, 2),
                rrotate(current, 13),
                (lrotate(current, 10))
            )
        end

        v2 = (current + v2) % 4294967296
        v3 = (v11 + v3) % 4294967296
        v4 = (v12 + v4) % 4294967296
        v5 = (v13 + v5) % 4294967296
        v6 = (v14 + v6) % 4294967296
        v7 = (v15 + v7) % 4294967296
        v8 = (v16 + v8) % 4294967296
        v9 = (v17 + v9) % 4294967296
    end

    p1[1] = v2
    p1[2] = v3
    p1[3] = v4
    p1[4] = v5
    p1[5] = v6
    p1[6] = v7
    p1[7] = v8
    p1[8] = v9
end

local function sha512_feed_128(p4, p5, p6, n6, p7)
    local v25 = p4[1]
    local v26 = p4[2]
    local v27 = p4[3]
    local v28 = p4[4]
    local v29 = p4[5]
    local v30 = p4[6]
    local v31 = p4[7]
    local v32 = p4[8]
    local v33 = p5[1]
    local v34 = p5[2]
    local v35 = p5[3]
    local v36 = p5[4]
    local v37 = p5[5]
    local v38 = p5[6]
    local v39 = p5[7]
    local v40 = p5[8]

    for i = n6, n6 + p7 - 1, 128 do
        local v41 = i

        for j = 1, 32 do
            v41 += 4

            local v65, v66, v67, v68 = string.byte(p6, v41 - 3, v41)

            t13[j] = ((v65 * 256 + v66) * 256 + v67) * 256 + v68
        end

        for j = 34, 160, 2 do
            local v69 = t13[j - 30]
            local v70 = t13[j - 31]
            local v71 = t13[j - 4]
            local v72 = t13[j - 5]
            local v73 = bxor(
                rshift(v69, 1) + lshift(v70, 31),
                rshift(v69, 8) + lshift(v70, 24),
                rshift(v69, 7) + lshift(v70, 25)
            ) % 4294967296 + bxor(
                rshift(v71, 19) + lshift(v72, 13),
                lshift(v71, 3) + rshift(v72, 29),
                rshift(v71, 6) + lshift(v72, 26)
            ) % 4294967296 + t13[j - 14] + t13[j - 32]
            local v74 = v73 % 4294967296

            t13[j - 1] = bxor(rshift(v70, 1) + lshift(v69, 31), rshift(v70, 8) + lshift(v69, 24), (rshift(v70, 7))) + bxor(
                rshift(v72, 19) + lshift(v71, 13),
                lshift(v72, 3) + rshift(v71, 29),
                (rshift(v72, 6))
            ) + t13[j - 15] + t13[j - 33] + (v73 - v74) / 4294967296
            t13[j] = v74
        end

        local current = v25
        local v42 = v26
        local v43 = v27
        local v44 = v28
        local v45 = v29
        local v46 = v30
        local v47 = v31
        local v48 = v32
        local v49 = v33
        local v50 = v34
        local v51 = v35
        local v52 = v36
        local v53 = v37
        local v54 = v38
        local v55 = v39
        local v56 = v40

        for j = 1, 80 do
            local v75 = j * 2
            local v76 = bxor(
                rshift(v45, 14) + lshift(v53, 18),
                rshift(v45, 18) + lshift(v53, 14),
                lshift(v45, 23) + rshift(v53, 9)
            ) % 4294967296 + (band(v45, v46) + band(-1 - v45, v47)) % 4294967296 + v48 + t1[j] + t13[v75]
            local v77 = v76 % 4294967296
            local v78 = bxor(
                rshift(v53, 14) + lshift(v45, 18),
                rshift(v53, 18) + lshift(v45, 14),
                lshift(v53, 23) + rshift(v45, 9)
            ) + band(v53, v54) + band(-1 - v53, v55) + v56 + t2[j] + t13[v75 - 1] + (v76 - v77) / 4294967296

            v48 = v47
            v56 = v55
            v47 = v46
            v55 = v54
            v46 = v45
            v54 = v53

            local v79 = v77 + v44

            v45 = v79 % 4294967296
            v53 = v78 + v52 + (v79 - v45) / 4294967296
            v44 = v43
            v52 = v51
            v43 = v42
            v51 = v50
            v42 = current
            v50 = v49

            local v80 = v77 + (band(v44, v43) + band(v42, (bxor(v44, v43)))) % 4294967296 + bxor(
                rshift(v42, 28) + lshift(v50, 4),
                lshift(v42, 30) + rshift(v50, 2),
                lshift(v42, 25) + rshift(v50, 7)
            ) % 4294967296

            current = v80 % 4294967296
            v49 = v78 + (band(v52, v51) + band(v50, (bxor(v52, v51)))) + bxor(
                rshift(v50, 28) + lshift(v42, 4),
                lshift(v50, 30) + rshift(v42, 2),
                lshift(v50, 25) + rshift(v42, 7)
            ) + (v80 - current) / 4294967296
        end

        local v57 = v25 + current

        v25 = v57 % 4294967296
        v33 = (v33 + v49 + (v57 - v25) / 4294967296) % 4294967296

        local v58 = v26 + v42

        v26 = v58 % 4294967296
        v34 = (v34 + v50 + (v58 - v26) / 4294967296) % 4294967296

        local v59 = v27 + v43

        v27 = v59 % 4294967296
        v35 = (v35 + v51 + (v59 - v27) / 4294967296) % 4294967296

        local v60 = v28 + v44

        v28 = v60 % 4294967296
        v36 = (v36 + v52 + (v60 - v28) / 4294967296) % 4294967296

        local v61 = v29 + v45

        v29 = v61 % 4294967296
        v37 = (v37 + v53 + (v61 - v29) / 4294967296) % 4294967296

        local v62 = v30 + v46

        v30 = v62 % 4294967296
        v38 = (v38 + v54 + (v62 - v30) / 4294967296) % 4294967296

        local v63 = v31 + v47

        v31 = v63 % 4294967296
        v39 = (v39 + v55 + (v63 - v31) / 4294967296) % 4294967296

        local v64 = v32 + v48

        v32 = v64 % 4294967296
        v40 = (v40 + v56 + (v64 - v32) / 4294967296) % 4294967296
    end

    p4[1] = v25
    p4[2] = v26
    p4[3] = v27
    p4[4] = v28
    p4[5] = v29
    p4[6] = v30
    p4[7] = v31
    p4[8] = v32
    p5[1] = v33
    p5[2] = v34
    p5[3] = v35
    p5[4] = v36
    p5[5] = v37
    p5[6] = v38
    p5[7] = v39
    p5[8] = v40
end

local function md5_feed_64(p8, p9, p10, p11)
    local v81 = p8[1]
    local v82 = p8[2]
    local v83 = p8[3]
    local v84 = p8[4]

    for i = p10, p10 + p11 - 1, 64 do
        local v85 = i

        for j = 1, 16 do
            v85 += 4

            local v89, v90, v91, v92 = string.byte(p9, v85 - 3, v85)

            t13[j] = ((v92 * 256 + v91) * 256 + v90) * 256 + v89
        end

        local current = v81
        local v86 = v82
        local v87 = v83
        local v88 = v84
        local n7 = 25

        for j = 1, 16 do
            local v93 = rrotate(band(v86, v87) + band(-1 - v86, v88) + current + t10[j] + t13[j], n7) + v86

            n7 = t12[n7]
            current = v88
            v88 = v87
            v87 = v86
            v86 = v93
        end

        local n8 = 27

        for j = 17, 32 do
            local v94 = rrotate(band(v88, v86) + band(-1 - v88, v87) + current + t10[j] + t13[(j * 5 - 4) % 16 + 1], n8) + v86

            n8 = t12[n8]
            current = v88
            v88 = v87
            v87 = v86
            v86 = v94
        end

        local n9 = 28

        for j = 33, 48 do
            local v95 = rrotate(bxor(bxor(v86, v87), v88) + current + t10[j] + t13[(j * 3 + 2) % 16 + 1], n9) + v86

            n9 = t12[n9]
            current = v88
            v88 = v87
            v87 = v86
            v86 = v95
        end

        local n10 = 26

        for j = 49, 64 do
            local v96 = rrotate(bxor(v87, (bor(v86, -1 - v88))) + current + t10[j] + t13[(j * 7 - 7) % 16 + 1], n10) + v86

            n10 = t12[n10]
            current = v88
            v88 = v87
            v87 = v86
            v86 = v96
        end

        v81 = (current + v81) % 4294967296
        v82 = (v86 + v82) % 4294967296
        v83 = (v87 + v83) % 4294967296
        v84 = (v88 + v84) % 4294967296
    end

    p8[1] = v81
    p8[2] = v82
    p8[3] = v83
    p8[4] = v84
end

local function sha1_feed_64(p12, p13, n11, p14)
    local v97 = p12[1]
    local v98 = p12[2]
    local v99 = p12[3]
    local v100 = p12[4]
    local v101 = p12[5]

    for i = n11, n11 + p14 - 1, 64 do
        local v102 = i

        for j = 1, 16 do
            v102 += 4

            local v107, v108, v109, v110 = string.byte(p13, v102 - 3, v102)

            t13[j] = ((v107 * 256 + v108) * 256 + v109) * 256 + v110
        end

        for j = 17, 80 do
            t13[j] = lrotate(bxor(t13[j - 3], t13[j - 8], t13[j - 14], t13[j - 16]), 1)
        end

        local current = v97
        local v103 = v98
        local v104 = v99
        local v105 = v100
        local v106 = v101

        for j = 1, 20 do
            local v111 = lrotate(current, 5) + band(v103, v104) + band(-1 - v103, v105) + 1518500249 + t13[j] + v106

            v106 = v105
            v105 = v104
            v104 = rrotate(v103, 2)
            v103 = current
            current = v111
        end

        for j = 21, 40 do
            local v112 = lrotate(current, 5) + bxor(v103, v104, v105) + 1859775393 + t13[j] + v106

            v106 = v105
            v105 = v104
            v104 = rrotate(v103, 2)
            v103 = current
            current = v112
        end

        for j = 41, 60 do
            local v113 = lrotate(current, 5) + band(v105, v104) + band(v103, (bxor(v105, v104))) + 2400959708 + t13[j] + v106

            v106 = v105
            v105 = v104
            v104 = rrotate(v103, 2)
            v103 = current
            current = v113
        end

        for j = 61, 80 do
            local v114 = lrotate(current, 5) + bxor(v103, v104, v105) + 3395469782 + t13[j] + v106

            v106 = v105
            v105 = v104
            v104 = rrotate(v103, 2)
            v103 = current
            current = v114
        end

        v97 = (current + v97) % 4294967296
        v98 = (v103 + v98) % 4294967296
        v99 = (v104 + v99) % 4294967296
        v100 = (v105 + v100) % 4294967296
        v101 = (v106 + v101) % 4294967296
    end

    p12[1] = v97
    p12[2] = v98
    p12[3] = v99
    p12[4] = v100
    p12[5] = v101
end

local function keccak_feed(p15, p16, p17, n12, p18, p19)
    local count = p19 / 8

    for i = n12, n12 + p18 - 1, p19 do
        local v115 = i

        for j = 1, count do
            local v166, v168, v169, v170 = string.byte(p17, v115 + 1, v115 + 4)

            p15[j] = bxor(p15[j], ((v170 * 256 + v169) * 256 + v168) * 256 + v166)
            v115 += 8

            local v167, v171, v172, v173 = string.byte(p17, v115 - 3, v115)

            p16[j] = bxor(p16[j], ((v173 * 256 + v172) * 256 + v171) * 256 + v167)
        end

        local v116 = p15[1]
        local v117 = p16[1]
        local v118 = p15[2]
        local v119 = p16[2]
        local v120 = p15[3]
        local v121 = p16[3]
        local v122 = p15[4]
        local v123 = p16[4]
        local v124 = p15[5]
        local v125 = p16[5]
        local v126 = p15[6]
        local v127 = p16[6]
        local v128 = p15[7]
        local v129 = p16[7]
        local v130 = p15[8]
        local v131 = p16[8]
        local v132 = p15[9]
        local v133 = p16[9]
        local v134 = p15[10]
        local v135 = p16[10]
        local v136 = p15[11]
        local v137 = p16[11]
        local v138 = p15[12]
        local v139 = p16[12]
        local v140 = p15[13]
        local v141 = p16[13]
        local v142 = p15[14]
        local v143 = p16[14]
        local v144 = p15[15]
        local v145 = p16[15]
        local v146 = p15[16]
        local v147 = p16[16]
        local v148 = p15[17]
        local v149 = p16[17]
        local v150 = p15[18]
        local v151 = p16[18]
        local v152 = p15[19]
        local v153 = p16[19]
        local v154 = p15[20]
        local v155 = p16[20]
        local v156 = p15[21]
        local v157 = p16[21]
        local v158 = p15[22]
        local v159 = p16[22]
        local v160 = p15[23]
        local v161 = p16[23]
        local v162 = p15[24]
        local v163 = p16[24]
        local v164 = p15[25]
        local v165 = p16[25]

        for j = 1, 24 do
            local v174 = bxor(v116, v126, v136, v146, v156)
            local v175 = bxor(v117, v127, v137, v147, v157)
            local v176 = bxor(v118, v128, v138, v148, v158)
            local v177 = bxor(v119, v129, v139, v149, v159)
            local v178 = bxor(v120, v130, v140, v150, v160)
            local v179 = bxor(v121, v131, v141, v151, v161)
            local v180 = bxor(v122, v132, v142, v152, v162)
            local v181 = bxor(v123, v133, v143, v153, v163)
            local v182 = bxor(v124, v134, v144, v154, v164)
            local v183 = bxor(v125, v135, v145, v155, v165)
            local v184 = bxor(v174, v178 * 2 + (v179 % 4294967296 - v179 % 2147483648) / 2147483648)
            local v185 = bxor(v175, v179 * 2 + (v178 % 4294967296 - v178 % 2147483648) / 2147483648)
            local v186 = bxor(v184, v118)
            local v187 = bxor(v185, v119)
            local v188 = bxor(v184, v128)
            local v189 = bxor(v185, v129)
            local v190 = bxor(v184, v138)
            local v191 = bxor(v185, v139)
            local v192 = bxor(v184, v148)
            local v193 = bxor(v185, v149)
            local v194 = bxor(v184, v158)
            local v195 = bxor(v185, v159)
            local v196 = (v188 % 4294967296 - v188 % 1048576) / 1048576 + v189 * 4096
            local v197 = (v189 % 4294967296 - v189 % 1048576) / 1048576 + v188 * 4096
            local v198 = (v192 % 4294967296 - v192 % 524288) / 524288 + v193 * 8192
            local v199 = (v193 % 4294967296 - v193 % 524288) / 524288 + v192 * 8192
            local v200 = v186 * 2 + (v187 % 4294967296 - v187 % 2147483648) / 2147483648
            local v201 = v187 * 2 + (v186 % 4294967296 - v186 % 2147483648) / 2147483648
            local v202 = v190 * 1024 + (v191 % 4294967296 - v191 % 4194304) / 4194304
            local v203 = v191 * 1024 + (v190 % 4294967296 - v190 % 4194304) / 4194304
            local v204 = v194 * 4 + (v195 % 4294967296 - v195 % 1073741824) / 1073741824
            local v205 = v195 * 4 + (v194 % 4294967296 - v194 % 1073741824) / 1073741824
            local v206 = bxor(v176, v180 * 2 + (v181 % 4294967296 - v181 % 2147483648) / 2147483648)
            local v207 = bxor(v177, v181 * 2 + (v180 % 4294967296 - v180 % 2147483648) / 2147483648)
            local v208 = bxor(v206, v120)
            local v209 = bxor(v207, v121)
            local v210 = bxor(v206, v130)
            local v211 = bxor(v207, v131)
            local v212 = bxor(v206, v140)
            local v213 = bxor(v207, v141)
            local v214 = bxor(v206, v150)
            local v215 = bxor(v207, v151)
            local v216 = bxor(v206, v160)
            local v217 = bxor(v207, v161)
            local v218 = (v212 % 4294967296 - v212 % 2097152) / 2097152 + v213 * 2048
            local v219 = (v213 % 4294967296 - v213 % 2097152) / 2097152 + v212 * 2048
            local v220 = (v216 % 4294967296 - v216 % 8) / 8 + v217 * 536870912 % 4294967296
            local v221 = (v217 % 4294967296 - v217 % 8) / 8 + v216 * 536870912 % 4294967296
            local v222 = v210 * 64 + (v211 % 4294967296 - v211 % 67108864) / 67108864
            local v223 = v211 * 64 + (v210 % 4294967296 - v210 % 67108864) / 67108864
            local v224 = v214 * 32768 + (v215 % 4294967296 - v215 % 131072) / 131072
            local v225 = v215 * 32768 + (v214 % 4294967296 - v214 % 131072) / 131072
            local v226 = (v208 % 4294967296 - v208 % 4) / 4 + v209 * 1073741824 % 4294967296
            local v227 = (v209 % 4294967296 - v209 % 4) / 4 + v208 * 1073741824 % 4294967296
            local v228 = bxor(v178, v182 * 2 + (v183 % 4294967296 - v183 % 2147483648) / 2147483648)
            local v229 = bxor(v179, v183 * 2 + (v182 % 4294967296 - v182 % 2147483648) / 2147483648)
            local v230 = bxor(v228, v122)
            local v231 = bxor(v229, v123)
            local v232 = bxor(v228, v132)
            local v233 = bxor(v229, v133)
            local v234 = bxor(v228, v142)
            local v235 = bxor(v229, v143)
            local v236 = bxor(v228, v152)
            local v237 = bxor(v229, v153)
            local v238 = bxor(v228, v162)
            local v239 = bxor(v229, v163)
            local v240 = v236 * 2097152 % 4294967296 + (v237 % 4294967296 - v237 % 2048) / 2048
            local v241 = v237 * 2097152 % 4294967296 + (v236 % 4294967296 - v236 % 2048) / 2048
            local v242 = v230 * 268435456 % 4294967296 + (v231 % 4294967296 - v231 % 16) / 16
            local v243 = v231 * 268435456 % 4294967296 + (v230 % 4294967296 - v230 % 16) / 16
            local v244 = v234 * 33554432 % 4294967296 + (v235 % 4294967296 - v235 % 128) / 128
            local v245 = v235 * 33554432 % 4294967296 + (v234 % 4294967296 - v234 % 128) / 128
            local v246 = (v238 % 4294967296 - v238 % 256) / 256 + v239 * 16777216 % 4294967296
            local v247 = (v239 % 4294967296 - v239 % 256) / 256 + v238 * 16777216 % 4294967296
            local v248 = (v232 % 4294967296 - v232 % 512) / 512 + v233 * 8388608 % 4294967296
            local v249 = (v233 % 4294967296 - v233 % 512) / 512 + v232 * 8388608 % 4294967296
            local v250 = bxor(v180, v174 * 2 + (v175 % 4294967296 - v175 % 2147483648) / 2147483648)
            local v251 = bxor(v181, v175 * 2 + (v174 % 4294967296 - v174 % 2147483648) / 2147483648)
            local v252 = bxor(v250, v124)
            local v253 = bxor(v251, v125)
            local v254 = bxor(v250, v134)
            local v255 = bxor(v251, v135)
            local v256 = bxor(v250, v144)
            local v257 = bxor(v251, v145)
            local v258 = bxor(v250, v154)
            local v259 = bxor(v251, v155)
            local v260 = bxor(v250, v164)
            local v261 = bxor(v251, v165)
            local v262 = v260 * 16384 + (v261 % 4294967296 - v261 % 262144) / 262144
            local v263 = v261 * 16384 + (v260 % 4294967296 - v260 % 262144) / 262144
            local v264 = v254 * 1048576 % 4294967296 + (v255 % 4294967296 - v255 % 4096) / 4096
            local v265 = v255 * 1048576 % 4294967296 + (v254 % 4294967296 - v254 % 4096) / 4096
            local v266 = v258 * 256 + (v259 % 4294967296 - v259 % 16777216) / 16777216
            local v267 = v259 * 256 + (v258 % 4294967296 - v258 % 16777216) / 16777216
            local v268 = v252 * 134217728 % 4294967296 + (v253 % 4294967296 - v253 % 32) / 32
            local v269 = v253 * 134217728 % 4294967296 + (v252 % 4294967296 - v252 % 32) / 32
            local v270 = (v256 % 4294967296 - v256 % 33554432) / 33554432 + v257 * 128
            local v271 = (v257 % 4294967296 - v257 % 33554432) / 33554432 + v256 * 128
            local v272 = bxor(v182, v176 * 2 + (v177 % 4294967296 - v177 % 2147483648) / 2147483648)
            local v273 = bxor(v183, v177 * 2 + (v176 % 4294967296 - v176 % 2147483648) / 2147483648)
            local v274 = bxor(v272, v126)
            local v275 = bxor(v273, v127)
            local v276 = bxor(v272, v136)
            local v277 = bxor(v273, v137)
            local v278 = bxor(v272, v146)
            local v279 = bxor(v273, v147)
            local v280 = bxor(v272, v156)
            local v281 = bxor(v273, v157)
            local v282 = v276 * 8 + (v277 % 4294967296 - v277 % 536870912) / 536870912
            local v283 = v277 * 8 + (v276 % 4294967296 - v276 % 536870912) / 536870912
            local v284 = v280 * 262144 + (v281 % 4294967296 - v281 % 16384) / 16384
            local v285 = v281 * 262144 + (v280 % 4294967296 - v280 % 16384) / 16384
            local v286 = (v274 % 4294967296 - v274 % 268435456) / 268435456 + v275 * 16
            local v287 = (v275 % 4294967296 - v275 % 268435456) / 268435456 + v274 * 16

            v174 = (v278 % 4294967296 - v278 % 8388608) / 8388608 + v279 * 512
            v175 = (v279 % 4294967296 - v279 % 8388608) / 8388608 + v278 * 512
            v176 = bxor(v272, v116)
            v177 = bxor(v273, v117)
            v178 = bxor(v176, (band(-1 - v196, v218)))
            v179 = bxor(v196, (band(-1 - v218, v240)))
            v120 = bxor(v218, (band(-1 - v240, v262)))
            v122 = bxor(v240, (band(-1 - v262, v176)))
            v124 = bxor(v262, (band(-1 - v176, v196)))
            v118 = v179
            v176 = bxor(v177, (band(-1 - v197, v219)))
            v179 = bxor(v197, (band(-1 - v219, v241)))
            v121 = bxor(v219, (band(-1 - v241, v263)))
            v123 = bxor(v241, (band(-1 - v263, v177)))
            v125 = bxor(v263, (band(-1 - v177, v197)))
            v119 = v179
            v177 = bxor(v242, (band(-1 - v264, v282)))
            v179 = bxor(v264, (band(-1 - v282, v198)))
            v180 = bxor(v282, (band(-1 - v198, v220)))
            v181 = bxor(v198, (band(-1 - v220, v242)))
            v134 = bxor(v220, (band(-1 - v242, v264)))
            v126 = v177
            v128 = v179
            v130 = v180
            v132 = v181
            v177 = bxor(v243, (band(-1 - v265, v283)))
            v179 = bxor(v265, (band(-1 - v283, v199)))
            v180 = bxor(v283, (band(-1 - v199, v221)))
            v181 = bxor(v199, (band(-1 - v221, v243)))
            v135 = bxor(v221, (band(-1 - v243, v265)))
            v127 = v177
            v129 = v179
            v131 = v180
            v133 = v181
            v177 = bxor(v200, (band(-1 - v222, v244)))
            v179 = bxor(v222, (band(-1 - v244, v266)))
            v180 = bxor(v244, (band(-1 - v266, v284)))
            v142 = bxor(v266, (band(-1 - v284, v200)))
            v144 = bxor(v284, (band(-1 - v200, v222)))
            v136 = v177
            v138 = v179
            v140 = v180
            v177 = bxor(v201, (band(-1 - v223, v245)))
            v179 = bxor(v223, (band(-1 - v245, v267)))
            v180 = bxor(v245, (band(-1 - v267, v285)))
            v143 = bxor(v267, (band(-1 - v285, v201)))
            v145 = bxor(v285, (band(-1 - v201, v223)))
            v137 = v177
            v139 = v179
            v141 = v180
            v177 = bxor(v268, (band(-1 - v286, v202)))
            v179 = bxor(v286, (band(-1 - v202, v224)))
            v180 = bxor(v202, (band(-1 - v224, v246)))
            v181 = bxor(v224, (band(-1 - v246, v268)))
            v154 = bxor(v246, (band(-1 - v268, v286)))
            v146 = v177
            v148 = v179
            v150 = v180
            v152 = v181
            v177 = bxor(v269, (band(-1 - v287, v203)))
            v179 = bxor(v287, (band(-1 - v203, v225)))
            v180 = bxor(v203, (band(-1 - v225, v247)))
            v181 = bxor(v225, (band(-1 - v247, v269)))
            v155 = bxor(v247, (band(-1 - v269, v287)))
            v147 = v177
            v149 = v179
            v151 = v180
            v153 = v181
            v177 = bxor(v226, (band(-1 - v248, v270)))
            v179 = bxor(v248, (band(-1 - v270, v174)))
            v180 = bxor(v270, (band(-1 - v174, v204)))
            v174 = bxor(v174, (band(-1 - v204, v226)))
            v164 = bxor(v204, (band(-1 - v226, v248)))
            v156 = v177
            v158 = v179
            v160 = v180
            v162 = v174
            v174 = bxor(v227, (band(-1 - v249, v271)))
            v177 = bxor(v249, (band(-1 - v271, v175)))
            v179 = bxor(v271, (band(-1 - v175, v205)))
            v175 = bxor(v175, (band(-1 - v205, v227)))
            v165 = bxor(v205, (band(-1 - v227, v249)))
            v157 = v174
            v159 = v177
            v161 = v179
            v163 = v175
            v116 = bxor(v178, t5[j])
            v117 = v176 + t6[j]
        end

        p15[1] = v116
        p16[1] = v117
        p15[2] = v118
        p16[2] = v119
        p15[3] = v120
        p16[3] = v121
        p15[4] = v122
        p16[4] = v123
        p15[5] = v124
        p16[5] = v125
        p15[6] = v126
        p16[6] = v127
        p15[7] = v128
        p16[7] = v129
        p15[8] = v130
        p16[8] = v131
        p15[9] = v132
        p16[9] = v133
        p15[10] = v134
        p16[10] = v135
        p15[11] = v136
        p16[11] = v137
        p15[12] = v138
        p16[12] = v139
        p15[13] = v140
        p16[13] = v141
        p15[14] = v142
        p16[14] = v143
        p15[15] = v144
        p16[15] = v145
        p15[16] = v146
        p16[16] = v147
        p15[17] = v148
        p16[17] = v149
        p15[18] = v150
        p16[18] = v151
        p15[19] = v152
        p16[19] = v153
        p15[20] = v154
        p16[20] = v155
        p15[21] = v156
        p16[21] = v157
        p15[22] = v158
        p16[22] = v159
        p15[23] = v160
        p16[23] = v161
        p15[24] = v162
        p16[24] = v163
        p15[25] = v164
        p16[25] = v165
    end
end

local function mul(p20, p21, p22, count)
    local v288 = table.create(count)
    local n13 = 0
    local n14 = 0
    local n15 = 1

    for i = 1, count do
        local v289 = i + 1 - #p21
        local v290 = math.min(i, #p20)

        for j = math.max(1, v289), v290 do
            n13 += p22 * p20[j] * p21[i + 1 - j]
        end

        local v291 = n13 % 16777216

        v288[i] = math.floor(v291)
        n13 = (n13 - v291) / 16777216
        n14 += v291 * n15
        n15 *= 16777216
    end

    return v288, n14
end

local n1 = 0
local t14 = { 4, 1, 2, -2, 2 }
local n2 = 4
local t15 = { 1 }
local current = t4
local v1 = t3

repeat
    n2 += t14[n2 % 6]

    local n16 = 1

    n16 += t14[n16 % 6]

    if n2 < n16 * n16 then
        local v292 = n2 ^ 0.3333333333333333
        local v293 = v292 * 1099511627776
        local v294 = math.floor(v293)
        local v295 = mul(table.create(1, v294), t15, 1, 2)
        local _, v296 = mul(v295, mul(v295, v295, 1, 4), -1, 4)
        local v297 = v295[2] % 65536 * 65536 + math.floor(v295[1] / 256)
        local v298 = v295[1] % 256 * 16777216 + math.floor(v296 * 4.625929269271485e-18 * v292 / n2)

        if n1 < 16 then
            local v300 = math.sqrt(n2)
            local v301 = v300 * 1099511627776
            local v302 = math.floor(v301)
            local v303 = mul(table.create(1, v302), t15, 1, 2)
            local _, v304 = mul(v303, v303, -1, 2)
            local v305 = v303[2] % 65536 * 65536 + math.floor(v303[1] / 256)
            local v306 = v303[1] % 256 * 16777216 + math.floor(v304 * 7.62939453125e-6 / v300)
            local v307 = n1 % 8 + 1

            t7[224][v307] = v306

            local v308 = v306 + v305 * 0

            current[v307] = v305
            v1[v307] = v308

            if v307 > 7 then
                current = t9[384]
                v1 = t8[384]
            end
        end

        n1 += 1

        local v299 = v298 % 4294967296 + v297 * 0

        t2[n1] = v297
        t1[n1] = v299
    elseif n2 % n16 ~= 0 then
        --[[ unverified: irreducible region — fallback structurer emitted blocks [2] ]]
        --[[ end unverified ]]
    end
until n1 > 79

for i = 224, 256, 32 do
    local t19 = {}
    local t20 = {}

    for j = 1, 8 do
        t19[j] = bxor(t3[j], 2779096485) % 4294967296
        t20[j] = bxor(t4[j], 2779096485) % 4294967296
    end

    sha512_feed_128(t19, t20, "SHA-512/" .. tostring(i) .. "�" .. string.rep("\0", 115) .. "X", 0, 128)
    t8[i] = t19
    t9[i] = t20
end

for i2 = 1, 64 do
    local v309, v310 = math.modf(math.abs((math.sin(i2))) * 65536)

    t10[i2] = v309 * 65536 + math.floor(v310 * 65536)
end

local n3 = 29

local function next_bit()
    local v311 = n3 % 2

    n3 = bxor((n3 - v311) / 2, v311 * 142)

    return v311
end

for i3 = 1, 24 do
    local n17 = 0
    local v312

    for _ = 1, 6 do
        v312 = v312 and v312 * v312 * 2 or 1

        local v316 = n3 % 2

        n3 = bxor((n3 - v316) / 2, v316 * 142)
        n17 += v316 * v312
    end

    local v313 = n3 % 2

    n3 = bxor((n3 - v313) / 2, v313 * 142)

    local v314 = v313 * v312
    local v315 = n17 + v314 * 0

    t6[i3] = v314
    t5[i3] = v315
end

local function sha256ext(p23, p24)
    local v317 = t7[p23]
    local n18 = 0
    local v318 = ""
    local v319 = table.create(8)
    local v320 = v317[1]
    local v321 = v317[2]
    local v322 = v317[3]
    local v323 = v317[4]
    local v324 = v317[5]
    local v325 = v317[6]
    local v326 = v317[7]
    local v327 = v317[8]

    v319[1] = v320
    v319[2] = v321
    v319[3] = v322
    v319[4] = v323
    v319[5] = v324
    v319[6] = v325
    v319[7] = v326
    v319[8] = v327

    local function partial(p25)
        if p25 then
            local v328 = #p25

            if v318 then
                n18 += v328

                local n19 = 0

                if v318 ~= "" and #v318 + v328 >= 64 then
                    n19 = 64 - #v318
                    sha256_feed_64(v319, v318 .. string.sub(p25, 1, n19), 0, 64)
                    v318 = ""
                end

                local v329 = v328 - n19
                local v330 = v329 % 64

                sha256_feed_64(v319, p25, n19, v329 - v330)
                v318 ..= string.sub(p25, v328 + 1 - v330)

                return partial
            end

            error("Adding more chunks is not allowed after receiving the result", 2)
        else
            if v318 then
                local v331 = table.create(10)

                v331[1] = v318
                v331[2] = "�"
                v331[3] = string.rep("\0", (-9 - n18) % 64 + 1)
                v318 = nil
                n18 *= 1.1102230246251565e-16

                for i = 4, 10 do
                    n18 = n18 % 1 * 256
                    v331[i] = string.char((math.floor(n18)))
                end

                local v332 = table.concat(v331)

                sha256_feed_64(v319, v332, 0, #v332)

                local count = p23 / 32

                for i = 1, count do
                    v319[i] = string.format("%08x", v319[i] % 4294967296)
                end

                v319 = table.concat(v319, "", 1, count)
            end

            return v319
        end
    end

    if p24 then
        return partial(p24)()
    end

    return partial
end

local function sha512ext(p26, p27)
    local n20 = 0
    local v333 = ""
    local v334 = table.pack(table.unpack(t8[p26]))
    local v335 = table.pack(table.unpack(t9[p26]))

    local function partial(p28)
        if p28 then
            local v336 = #p28

            if v333 then
                n20 += v336

                local n21 = 0

                if v333 ~= "" and #v333 + v336 >= 128 then
                    n21 = 128 - #v333
                    sha512_feed_128(v334, v335, v333 .. string.sub(p28, 1, n21), 0, 128)
                    v333 = ""
                end

                local v337 = v336 - n21
                local v338 = v337 % 128

                sha512_feed_128(v334, v335, p28, n21, v337 - v338)
                v333 ..= string.sub(p28, v336 + 1 - v338)

                return partial
            end

            error("Adding more chunks is not allowed after receiving the result", 2)
        else
            if v333 then
                local v339 = table.create(10)

                v339[1] = v333
                v339[2] = "�"
                v339[3] = string.rep("\0", (-17 - n20) % 128 + 9)
                v333 = nil
                n20 *= 1.1102230246251565e-16

                for i = 4, 10 do
                    n20 = n20 % 1 * 256
                    v339[i] = string.char((math.floor(n20)))
                end

                local v340 = table.concat(v339)

                sha512_feed_128(v334, v335, v340, 0, #v340)

                local count = math.ceil(p26 / 64)

                for i = 1, count do
                    v334[i] = string.format("%08x", v335[i] % 4294967296) .. string.format("%08x", v334[i] % 4294967296)
                end

                v335 = nil
                v334 = string.sub(table.concat(v334, "", 1, count), 1, p26 / 4)
            end

            return v334
        end
    end

    if p27 then
        return partial(p27)()
    end

    return partial
end

local function md5(p29)
    local v341 = table.create(4)
    local n22 = 0
    local v342 = ""
    local v343 = t11[1]
    local v344 = t11[2]
    local v345 = t11[3]
    local v346 = t11[4]

    v341[1] = v343
    v341[2] = v344
    v341[3] = v345
    v341[4] = v346

    local function partial(p30)
        if p30 then
            local v347 = #p30

            if v342 then
                n22 += v347

                local n23 = 0

                if v342 ~= "" and #v342 + v347 >= 64 then
                    n23 = 64 - #v342
                    md5_feed_64(v341, v342 .. string.sub(p30, 1, n23), 0, 64)
                    v342 = ""
                end

                local v348 = v347 - n23
                local v349 = v348 % 64

                md5_feed_64(v341, p30, n23, v348 - v349)
                v342 ..= string.sub(p30, v347 + 1 - v349)

                return partial
            end

            error("Adding more chunks is not allowed after receiving the result", 2)
        else
            if v342 then
                local v350 = table.create(11)

                v350[1] = v342
                v350[2] = "�"
                v350[3] = string.rep("\0", (-9 - n22) % 64)
                v342 = nil
                n22 *= 8

                for i = 4, 11 do
                    local v352 = n22 % 256

                    v350[i] = string.char(v352)
                    n22 = (n22 - v352) / 256
                end

                local v351 = table.concat(v350)

                md5_feed_64(v341, v351, 0, #v351)

                for i = 1, 4 do
                    v341[i] = string.format("%08x", v341[i] % 4294967296)
                end

                v341 = string.gsub(table.concat(v341), "(..)(..)(..)(..)", "%4%3%2%1")
            end

            return v341
        end
    end

    if p29 then
        return partial(p29)()
    end

    return partial
end

local function sha1(p31)
    local v353 = table.pack(table.unpack(t11))
    local n24 = 0
    local v354 = ""

    local function partial(p32)
        if p32 then
            local v355 = #p32

            if v354 then
                n24 += v355

                local n25 = 0

                if v354 ~= "" and #v354 + v355 >= 64 then
                    n25 = 64 - #v354
                    sha1_feed_64(v353, v354 .. string.sub(p32, 1, n25), 0, 64)
                    v354 = ""
                end

                local v356 = v355 - n25
                local v357 = v356 % 64

                sha1_feed_64(v353, p32, n25, v356 - v357)
                v354 ..= string.sub(p32, v355 + 1 - v357)

                return partial
            end

            error("Adding more chunks is not allowed after receiving the result", 2)
        else
            if v354 then
                local v358 = table.create(10)

                v358[1] = v354
                v358[2] = "�"
                v358[3] = string.rep("\0", (-9 - n24) % 64 + 1)
                v354 = nil
                n24 *= 1.1102230246251565e-16

                for i = 4, 10 do
                    n24 = n24 % 1 * 256
                    v358[i] = string.char((math.floor(n24)))
                end

                local v359 = table.concat(v358)

                sha1_feed_64(v353, v359, 0, #v359)

                for i = 1, 5 do
                    v353[i] = string.format("%08x", v353[i] % 4294967296)
                end

                v353 = table.concat(v353)
            end

            return v353
        end
    end

    if p31 then
        return partial(p31)()
    end

    return partial
end

local function keccak(p33, p34, p35, p36)
    if type(p34) ~= "number" then
        error("Argument 'digest_size_in_bytes' must be a number", 2)
    end

    local v360 = ""
    local v361 = table.create(25, 0)
    local v362 = table.create(25, 0)
    local get_next_part_of_digest

    local function partial(p37)
        if p37 then
            local v363 = #p37

            if v360 then
                local n26 = 0

                if v360 ~= "" and p33 <= #v360 + v363 then
                    n26 = p33 - #v360
                    keccak_feed(v361, v362, v360 .. string.sub(p37, 1, n26), 0, p33, p33)
                    v360 = ""
                end

                local v364 = v363 - n26
                local v365 = v364 % p33

                keccak_feed(v361, v362, p37, n26, v364 - v365, p33)
                v360 ..= string.sub(p37, v363 + 1 - v365)

                return partial
            end

            error("Adding more chunks is not allowed after receiving the result", 2)
        else
            if v360 then
                local v366 = if p35 then 31 else 6

                v360 ..= #v360 + 1 == p33 and string.char(v366 + 128)
                    or string.char(v366) .. string.rep("\0", (-2 - #v360) % p33) .. "�"
                keccak_feed(v361, v362, v360, 0, #v360, p33)
                v360 = nil

                local n27 = 0
                local v367 = math.floor(p33 / 8)
                local t21 = {}

                local function get_next_qwords_of_digest(count)
                    if v367 <= n27 then
                        keccak_feed(v361, v362, "\0\0\0\0\0\0\0\0", 0, 8, 8)
                        n27 = 0
                    end

                    count = math.floor((math.min(count, v367 - n27)))

                    for i = 1, count do
                        t21[i] = string.format("%08x", v362[n27 + i] % 4294967296) .. string.format("%08x", v361[n27 + i] % 4294967296)
                    end

                    n27 += count

                    return string.gsub(
                        table.concat(t21, "", 1, count),
                        "(..)(..)(..)(..)(..)(..)(..)(..)",
                        "%8%7%6%5%4%3%2%1"
                    ), count * 8
                end

                local t22 = {}
                local v368 = ""
                local n28 = 0

                local function get_next_part_of_digest2(p38)
                    p38 = p38 or 1

                    if p38 <= n28 then
                        n28 -= p38

                        local v369 = p38 * 2
                        local v370 = string.sub(v368, 1, v369)

                        v368 = string.sub(v368, v369 + 1)

                        return v370
                    end

                    local n29 = 0

                    if n28 > 0 then
                        n29 = 1
                        t22[n29] = v368
                        p38 -= n28
                    end

                    while p38 >= 8 do
                        local v371, v372 = get_next_qwords_of_digest(p38 / 8)

                        n29 += 1
                        t22[n29] = v371
                        p38 -= v372
                    end

                    if p38 > 0 then
                        v368, n28 = get_next_qwords_of_digest(1)
                        n29 += 1
                        t22[n29] = get_next_part_of_digest2(p38)
                    else
                        v368 = ""
                        n28 = 0
                    end

                    return table.concat(t22, "", 1, n29)
                end

                if p34 < 0 then
                    get_next_part_of_digest = get_next_part_of_digest2
                else
                    get_next_part_of_digest = get_next_part_of_digest2(p34)
                end
            end

            return get_next_part_of_digest
        end
    end

    if p36 then
        return partial(p36)()
    end

    return partial
end

local function HexToBinFunction(p39)
    return (string.char((tonumber(p39, 16))))
end

local function hex2bin(p40)
    return (string.gsub(p40, "%x%x", HexToBinFunction))
end

local t16 = {
    ["+"] = 62,
    ["-"] = 62,
    [62] = "+",
    ["/"] = 63,
    _ = 63,
    [63] = "/",
    ["="] = -1,
    ["."] = -1,
    [-1] = "="
}
local n4 = 0

for _, value in ipairs({ "AZ", "az", "09" }) do
    local v373 = string.byte(value, 2)

    for i4 = string.byte(value), v373 do
        local v374 = string.char(i4)

        t16[v374] = n4
        t16[n4] = v374
        n4 += 1
    end
end

local function bin2base64(list)
    local v375 = math.ceil(#list / 3)
    local v376 = table.create(v375)
    local n30 = 0

    for i = 1, #list, 3 do
        local v377, v378, v379, v380 = string.byte(string.sub(list, i, i + 2) .. "\0", 1, -1)

        n30 += 1
        v376[n30] = t16[math.floor(v377 / 4)] .. t16[v377 % 4 * 16 + math.floor(v378 / 16)] .. t16[v379
            and v378 % 16 * 4 + math.floor(v379 / 64)
            or -1] .. t16[v380 and v379 % 64 or -1]
    end

    return table.concat(v376)
end

local function base642bin(p41)
    local t23 = {}
    local n31 = 3

    for match, v381 in string.gmatch(string.gsub(p41, "%s+", ""), "()(.)") do
        local v382 = t16[v381]

        if v382 < 0 then
            n31 -= 1
            v382 = 0
        end

        local v383 = match % 4

        if v383 > 0 then
            t23[-v383] = v382
        else
            local v384 = t23[-1] * 4 + math.floor(t23[-2] / 16)
            local v385 = t23[-2] % 16 * 16 + math.floor(t23[-3] / 4)
            local v386 = t23[-3] % 4 * 64 + v382

            t23[#t23 + 1] = string.sub(string.char(v384, v385, v386), 1, n31)
        end
    end

    return table.concat(t23)
end

local t17

local function pad_and_xor(p42, p43, p44)
    return string.gsub(p42, ".", function(p45)
        return (string.char((bxor(string.byte(p45), p44))))
    end) .. string.rep(string.char(p44), p43 - #p42)
end

local t18 = {}

for i5 = 0, 255 do
    t18[string.format("%02x", i5)] = string.char(i5)
end

local function hmac(p46, p47, p48, p49)
    local v387 = t17[p46]

    if not v387 then
        error("Unknown hash function", 2)
    end

    if v387 < #p47 then
        p47 = string.gsub(p46(p47), "%x%x", HexToBinFunction)
    end

    local v388 = p46()
    local v389 = p47
    local n32 = 54
    local v390 = v388(string.gsub(v389, ".", function(p45)
        return (string.char((bxor(string.byte(p45), n32))))
    end) .. string.rep("6", v387 - #v389))
    local v391

    local function partial(p50)
        if not p50 then
            local v392 = v391

            if not v392 then
                local v393 = p47
                local n33 = 92

                v392 = p46((string.gsub(v393, ".", function(p45)
                    return (string.char((bxor(string.byte(p45), n33))))
                end) .. string.rep("\\", v387 - #v393)) .. string.gsub(v390(), "%x%x", HexToBinFunction))
            end

            v391 = v392

            return v391
        end

        if v391 then
            error("Adding more chunks is not allowed after receiving the result", 2)
        else
            v390(p50)

            return partial
        end
    end

    if p48 then
        local v394 = partial(p48)()

        return p49 and string.gsub(v394, "%x%x", t18) or v394
    end

    return partial
end

local HashLib = {
    md5 = md5,
    sha1 = sha1,
    sha224 = function(p51)
        return sha256ext(224, p51)
    end,
    sha256 = function(p52)
        return sha256ext(256, p52)
    end,
    sha512_224 = function(p53)
        return sha512ext(224, p53)
    end,
    sha512_256 = function(p54)
        return sha512ext(256, p54)
    end,
    sha384 = function(p55)
        return sha512ext(384, p55)
    end,
    sha512 = function(p56)
        return sha512ext(512, p56)
    end,
    sha3_224 = function(p57)
        return keccak(144, 28, false, p57)
    end,
    sha3_256 = function(p58)
        return keccak(136, 32, false, p58)
    end,
    sha3_384 = function(p59)
        return keccak(104, 48, false, p59)
    end,
    sha3_512 = function(p60)
        return keccak(72, 64, false, p60)
    end,
    shake128 = function(p61, p62)
        return keccak(168, p62, true, p61)
    end,
    shake256 = function(p63, p64)
        return keccak(136, p64, true, p63)
    end,
    hmac = hmac,
    hex_to_bin = hex2bin,
    base64_to_bin = base642bin,
    bin_to_base64 = bin2base64,
    base64_encode = Base64.Encode,
    base64_decode = Base64.Decode
}

t17 = {
    [HashLib.md5] = 64,
    [HashLib.sha1] = 64,
    [HashLib.sha224] = 64,
    [HashLib.sha256] = 64,
    [HashLib.sha512_224] = 128,
    [HashLib.sha512_256] = 128,
    [HashLib.sha384] = 128,
    [HashLib.sha512] = 128,
    [HashLib.sha3_224] = 144,
    [HashLib.sha3_256] = 136,
    [HashLib.sha3_384] = 104,
    [HashLib.sha3_512] = 72
}

return HashLib
