extensions [sound]

globals
[
  nn_date ; export for file name

; variables
  ttl_aban
  ttl_demo
  r_validation ; use in-radius to validate model. correct predictions are in count radius of r_validation of ground truth

  ;input - interface
  ;n_aband_everystep
  ;n_sample_pool
;  r_neighborhood ; use in-radius to define neighborhood. count # of abandonment in radius of r_neighborhood
  n_demo_everystep

  ;coef_if_aban_in_neigbr
  ;coef_if_high_pertg_aban
  ;coef_front_size
  ;coef_near_amenity?
  ;coef_house_age
  ;coef_n_311calls
  ;coef_hsale_price_sq

;  Metrics
  m_TP ; true positive
  m_FN ; false negative
]

turtles-own
[]

patches-own
[ land_type
  pstatus
  studyarea?
;  variables
  neigbr_aban_n
  if_aban_in_neigbr  ; binary. replace "neigbr_aban_n" & "dist_near_aban"
  lot_front_size
  near_amenity?
  poverty_rate
  house_age
  n_311_train_0310
  n_311_test_1113
  n_311_simu_0813
  hsale_price_sq
;  ground truth in-radius 10 grid
  gtruth_n_aban_train
  gtruth_n_aban_test
  gtruth_n_aban_simu
  gtruth_n_aban_all
; scores for plots
  s_if_aban_in_neigbr
  s_front_size
  s_near_amenity?
  s_house_age
  s_n_311calls
  s_hsale_price_sq
; scores for update
  p1     ; static, only calculate once
  p2     ; dynamic, update every tick
  pscore
; variable to distinguish the abandoned patches produced by the model: abandoned via calcualtion
  if_new_aban
  if_new_demo
  if_demo_fulfill
  if_pred_aban_fulfill

  ab_03
  ab_05
  ab_06
  ab_07
  ab_08
  ab_09
  ab_10
  ab_11
  ab_12
  ab_13
  de_03
  de_05
  de_06
  de_07
  de_08
  de_09
  de_10
  de_11
  de_12
  de_13
  ;training
  ab_train_0310
  de_train_0310
  ;testing
  ab_test_1113
  de_test_1113
  ;simulation
  ab_s_prep_0306
  de_s_prep_0306
  ab_s_simu_0713
  de_s_simu_0713
  owner_occ_pctg
  simu_near_public_interests
  simu_near_commercial_coridors

  ;predicted_abandonment (for validation only)
  n_ab_predict
  ; density visualization: abandonment in neighborhood raidus
  re_aban_in_neighbr
]

to Setup
  ca
  set nn_date "1625_test"                                    ;_train_test_all_update
  set r_neighborhood 22 ; radius = 1320 feet = 0.25 mile
  set r_validation 22 ; radius = 1320 feet = 0.25 mile

  set m_TP 0 ; true positive
  set m_FN 0 ; false negative

  ask patches [
    set pcolor white
    set pstatus 0
    set studyarea? 0
    set neigbr_aban_n 0
    set if_aban_in_neigbr 0
    set if_new_aban false
    set if_new_demo false
    set n_ab_predict 0
    set if_demo_fulfill "NA"
    set if_pred_aban_fulfill "NA"
  ]

  setup_gis_environment
  set ttl_aban count patches with [ab_test_1113 > 0 and ab_train_0310 = 0]           ;_train_test_all_update
  set ttl_demo count patches with [de_test_1113 > 0 and de_train_0310 = 0]           ;_train_test_all_update
  set n_demo_everystep ceiling (n_aband_everystep * ttl_demo / ttl_aban)
  ask patches with [de_test_1113 > 0 and de_train_0310 = 0] [set if_demo_fulfill "No"]

  print word "estimated total # aban: "  ttl_aban
  print word "estimated total # demo: "  ttl_demo
  print word "Every step aban: "  n_aband_everystep
  print word "Every step demo: "  n_demo_everystep
end

to groundtruth_Abandon_demolition_2011_13
  ask patches with [ab_test_1113 = 1 and ab_train_0310 = 0][
    to_abandon
    set if_new_aban true
  ]
  ask patches with [de_test_1113 = 1 and de_train_0310 = 0] [to_demolition]
;  count_aban_in_neighd_studyarea
  validation_aban_index_2
;  export-world (word "Result_worldview_TEST1113_ground_truth" nn_date ".csv")
end

to Abandon_demolition_2003_2010                 ;_train_test_all_update
  let select_patch_1 patches with [ab_train_0310 = 1]
  ask select_patch_1 [to_abandon_init]
  let select_patch_2 patches with [ab_train_0310 = 1 and de_train_0310 = 1]
  ask select_patch_2 [to_demolition]
end

to to_abandon_init    ;;; patch level
  set pstatus "abandoned"
  set pcolor 12
  set pscore -999
end

to to_abandon    ;;; patch level
  set pstatus "abandoned"
  set pcolor red
  set pscore -999
  set if_pred_aban_fulfill "No"
end

to to_demolition    ;;; patch level
  set pstatus "demolished"
  set pcolor black
  set pscore -999
end

to start_calculation
  let occ_p patches with [land_type = "residential"]
  ask occ_p [
    set neigbr_aban_n count patches with [pstatus = "abandoned"] in-radius r_neighborhood
    ifelse neigbr_aban_n > 0 [set if_aban_in_neigbr 1][set if_aban_in_neigbr 0]

    set s_front_size coef_front_size * lot_front_size
    set s_near_amenity? coef_near_amenity? * near_amenity?
    set s_house_age coef_house_age * house_age
    set s_n_311calls coef_n_311calls * n_311_test_1113                ;_train_test_all_update
    set s_hsale_price_sq coef_hsale_price_sq * hsale_price_sq

    set p1  s_front_size + s_near_amenity? + s_house_age + s_n_311calls + s_hsale_price_sq
  ]
end

to Go
  rand_abandonment_update
  rand_demolition_update
  set ttl_aban ttl_aban - n_aband_everystep
;  print word "estimated # remaining ticks:"  ttl_aban
;  do-plots
  if ttl_aban <= 79 [
;    validation_aban_index
    validation_aban_index_2
    count_aban_in_neighd_studyarea
    sound:play-note "TRUMPET" 60 64 2
    export-world (word "Result_worldview_TEST1113_" nn_date "_step_64_" random-float 1.0 ".csv")    ;_train_test_all_update
;    export-world (word "Result_worldview_TEST1113_" nn_date "_" random-float 1.0 ".csv")    ;_train_test_all_update
    stop ]
end

to count_aban_in_neighd_studyarea
  ask patches with [land_type = "residential"][
    set re_aban_in_neighbr count patches with [pstatus = "abandoned" and if_new_aban = true] in-radius r_neighborhood
  ]
end


to rand_abandonment_update
  let occ_p patches with [pstatus = "occupied"]
  ask occ_p [
    ; update dynamic variable scores
    ifelse neigbr_aban_n > 0 [set if_aban_in_neigbr 1] [set if_aban_in_neigbr 0]

    set s_if_aban_in_neigbr coef_if_aban_in_neigbr * if_aban_in_neigbr
    set pscore p1 + s_if_aban_in_neigbr
  ]
  let select_patch max-n-of n_sample_pool occ_p [pscore]
  ask n-of n_aband_everystep select_patch [
    set if_new_aban true
    to_abandon
    update_neigh_score_aban
  ]
end

to update_neigh_score_aban   ;patch-level
  ask patches in-radius r_neighborhood with [land_type = "residential"][
    set neigbr_aban_n neigbr_aban_n + 1
  ]
end

to rand_demolition_update
  let x 0
  while [ x < n_demo_everystep] [
    set x x + 1
    let select_patch patches with [if_demo_fulfill = "No" and neigbr_aban_n > 0]     ;_train_test_all_update
    if count select_patch > 0 [
      ask one-of select_patch [demolition_action]
    ]
  ]
end

to demolition_action    ; patch level (ground truth demolished parcel)
  let select_patch_abandoned patches with [pstatus = "abandoned"] in-radius r_neighborhood
  ask min-one-of select_patch_abandoned [distance myself] [
    set if_new_demo true
    to_demolition
    update_neigh_score_demo
  ]
  set if_demo_fulfill "Yes"
end


to update_neigh_score_demo   ;patch-level
  ask patches in-radius r_neighborhood with [land_type = "residential"][    ;     pstatus = "occupied"
    set neigbr_aban_n neigbr_aban_n - 1
  ]
end

;to validation_aban_index
;  let residential_aban_patch patches with [land_type = "residential" and ab_test_1113 = 1 and ab_train_0310 = 0]     ;_train_test_all_update
;  ask residential_aban_patch [
;    set n_ab_predict count patches with [if_new_aban = true] in-radius r_validation  ; radius = 600 feet, include self
;    ifelse n_ab_predict > 0 [set m_TP m_TP + 1][set m_FN m_FN + 1]
;  ]
;  show (word "true positive: " (m_TP / count residential_aban_patch))
;  show (word "false negative: " (m_FN / count residential_aban_patch))
;end

to validation_aban_index_2
  let residential_aban_patch patches with [land_type = "residential" and ab_test_1113 = 1 and ab_train_0310 = 0]
  ask residential_aban_patch [
    let path_pred_aban_nonfil patches with [if_new_aban = true and if_pred_aban_fulfill = "No"] in-radius r_validation
    set n_ab_predict count path_pred_aban_nonfil
    ifelse n_ab_predict > 0 [
      set m_TP m_TP + 1
      ask min-one-of path_pred_aban_nonfil [distance myself] [set if_pred_aban_fulfill "Yes"]
    ][
      set m_FN m_FN + 1
    ]
  ]
  show (word "true positive: " (m_TP / count residential_aban_patch))
  show (word "false negative: " (m_FN / count residential_aban_patch))
end

to setup_gis_environment
  show "Loading Environment"
  file-open "1428_environment_patches_2000feet_simulation_noheader.txt"
  while [ not file-at-end? ]
  [ let ycol file-read
    let xcol file-read
    let sarea file-read
    let land_use_type file-read

    let aban_03 file-read
    let aban_05 file-read
    let aban_06 file-read
    let aban_07 file-read
    let aban_08 file-read
    let aban_09 file-read
    let aban_10 file-read
    let aban_11 file-read
    let aban_12 file-read
    let aban_13 file-read

    let demo_03 file-read
    let demo_05 file-read
    let demo_06 file-read
    let demo_07 file-read
    let demo_08 file-read
    let demo_09 file-read
    let demo_10 file-read
    let demo_11 file-read
    let demo_12 file-read
    let demo_13 file-read

    let front_size file-read
    let n_abandonment_neigbor_4cells file-read
    let half_mile_amenity file-read
    let interpolated_2020_yr_blt file-read
    let interpolated_hsale file-read
    let percentage_poverty file-read
    let call_311_200810 file-read
    let call_311_201113 file-read
    let percentage_owner_occupied file-read
    let simu_amenity_1000feet file-read
    let simu_commercial_coridor_1000feet file-read
    let call_311_200813 file-read
    ; training
    let aban0310 file-read
    let demo0310 file-read
    ; testing
    let aban1113 file-read
    let demo1113 file-read
    ; all
    let aban_all file-read
    let demo_all file-read
    ; simulation
    let aban_s_prep file-read
    let demo_s_prep file-read
    let aban_s_simu file-read
    let demo_s_simu file-read
    ; ground truth
    let grth_train_aban_10celllls file-read
    let grth_ttest_aban_10celllls file-read
    let grth_simul_aban_10celllls file-read
    let grth_aaall_aban_10celllls file-read

    ask patch xcol ycol
    [ set land_type land_use_type
      set studyarea? sarea
      set lot_front_size front_size
      set near_amenity? half_mile_amenity
      set poverty_rate percentage_poverty
      set house_age interpolated_2020_yr_blt
      set n_311_train_0310 call_311_200810
      set n_311_test_1113 call_311_201113
      set n_311_simu_0813 call_311_200813
      set hsale_price_sq interpolated_hsale
      set owner_occ_pctg percentage_owner_occupied

      set ab_03 aban_03
      set ab_05 aban_05
      set ab_06 aban_06
      set ab_07 aban_07
      set ab_08 aban_08
      set ab_09 aban_09
      set ab_10 aban_10
      set ab_11 aban_11
      set ab_12 aban_12
      set ab_13 aban_13
      set de_03 demo_03
      set de_05 demo_05
      set de_06 demo_06
      set de_07 demo_07
      set de_08 demo_08
      set de_09 demo_09
      set de_10 demo_10
      set de_11 demo_11
      set de_12 demo_12
      set de_13 demo_13

      ; training
      set ab_train_0310 aban0310
      set de_train_0310 demo0310
      ; testing
      set ab_test_1113 aban1113
      set de_test_1113 demo1113
      ; simulation
      set ab_s_prep_0306 aban_s_prep
      set de_s_prep_0306 demo_s_prep
      set ab_s_simu_0713 aban_s_simu
      set de_s_simu_0713 demo_s_simu
      set simu_near_public_interests simu_amenity_1000feet
      set simu_near_commercial_coridors simu_commercial_coridor_1000feet

      ; ground truth
      set gtruth_n_aban_train grth_train_aban_10celllls
      set gtruth_n_aban_test grth_ttest_aban_10celllls
      set gtruth_n_aban_simu grth_simul_aban_10celllls
      set gtruth_n_aban_all grth_aaall_aban_10celllls

      if studyarea? = 1 [
        set pcolor black
        set_land_household
      ]
    ]
  ]
  file-close
end

to set_land_household
  if land_type = "residential" [
    set pcolor yellow
    set pstatus "occupied"
  ]
  if land_type = "park" or land_type = "garden" [set pcolor green]
  if land_type = "museum" or land_type = "library" [set pcolor cyan]
  if land_type = "school" or land_type = "college" [set pcolor pink]
  if land_type = "police_station" or land_type = "fire_station" [set pcolor brown]
  if land_type = "hospital" [set pcolor orange]

end
@#$#@#$#@
GRAPHICS-WINDOW
210
10
772
758
-1
-1
2.2
1
1
1
1
1
0
1
1
1
0
251
0
335
0
0
1
ticks
30.0

BUTTON
22
10
86
43
Setup
Setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
21
46
192
79
Aban Demo 2003-2010
Abandon_demolition_2003_2010
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
91
10
154
43
Go
Go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

INPUTBOX
21
321
175
381
coef_if_aban_in_neigbr
1.0
1
0
Number

INPUTBOX
22
384
177
444
coef_front_size
-0.7
1
0
Number

BUTTON
21
81
192
114
Initialize HH score
start_calculation
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

INPUTBOX
22
446
177
506
coef_near_amenity?
-0.01
1
0
Number

INPUTBOX
22
509
177
569
coef_house_age
0.04
1
0
Number

INPUTBOX
21
572
176
632
coef_n_311calls
0.016
1
0
Number

INPUTBOX
21
635
176
695
coef_hsale_price_sq
-0.035
1
0
Number

INPUTBOX
22
117
137
177
n_aband_everystep
5.0
1
0
Number

INPUTBOX
23
179
111
239
n_sample_pool
200.0
1
0
Number

INPUTBOX
113
179
210
239
r_neighborhood
22.0
1
0
Number

@#$#@#$#@
## WHAT IS IT?
This study uses the agent-based approach to explore alternative demolition and neighborhood revitalization policies, built on previous studies on abandonment in Buffalo and other cities. We developed a spatially explicit agent-based modeling framework to simulate four demolition policy scenarios: 1) random demolition; 2) targeted demolition in the areas with the highest abandonment density and near amenities with public interests; 3) targeted demolition in the areas with the highest abandonment density and near commercial corridors, and 4) targeted demolition in the areas with the highest owner-occupied housing rates.

## HOW IT WORKS

There are two types of agents in our model: households and the city. We assumed that each residential parcel is one household agent, and each household agent assesses their level of dissatisfaction or satisfaction based on the site attributes and neighborhood characteristics. 

The city agent made decisions about demolishing abandoned properties. During the model training and testing process period, the city agent made demolition decisions based on real-world data using the city’s demolition list data. For policy simulations, the city agent applied different demolition strategies based on the designed policy scenarios. 

## HOW TO USE IT

'Setup': load the GIS environment of the study area. 
'Aban Demo 2003": initialize the ground-truth of abandonment and demolition as of in 2003 (when the modeling period starts). 
'Initialize HH satisfaction': initialize household satisfaction level. 
'Go': run the model 


## THINGS TO NOTICE

The environment in which the agents interact is a geographic space represented by a 60 x 60-foot grid to match roughly the average size of residential parcels in the study area. There are two components included in the environmental system including building attributes and neighborhood characteristics. These are variables used by the agents to determine the statuses of parcels. There are three possible cell statuses for every residential parcel in the study area with only one status for any time step for each parcel. Five properties were abandoned at each time step. The model stopped until the number of abandoned properties matched the ground truth data. There were 2,913 houses abandoned during the years 2004-2010. Thus, our model used 583 steps to represent the abandonment process between 2004-2010. 

## THINGS TO TRY


## EXTENDING THE MODEL


## NETLOGO FEATURES

## RELATED MODELS

We used the year 2003 ground-truth data for model setup, the years 2004-2010 data for training and calibration, and the years 2011-2013 data for validation. 

## CREDITS AND REFERENCES

A reference to the paper will be added later. 
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.2.2
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="experiment" repetitions="1" runMetricsEveryStep="false">
    <setup>Setup
Abandon_demolition_2003_2010
start_calculation</setup>
    <go>Go</go>
    <final>export-world (word "Result_worldview_dist_" coef_hsale_price_sq"and"coef_poverty_rate ".csv")</final>
    <exitCondition>ttl_aban &lt;= 0</exitCondition>
    <steppedValueSet variable="coef_hsale_price_sq" first="-0.05" step="0.005" last="0"/>
    <steppedValueSet variable="coef_poverty_rate" first="0" step="0.001" last="0.01"/>
  </experiment>
  <experiment name="EXP_2" repetitions="1" runMetricsEveryStep="false">
    <setup>Setup
Abandon_demolition_2003_2010
start_calculation</setup>
    <go>Go</go>
    <final>export-world (word "Result_worldview_value_r_neighborhood"r_neighborhood"_" coef_if_aban_in_neigbr"_" coef_front_size"_" coef_near_amenity? "_" coef_poverty_rate"_"coef_house_age "_"coef_n_311calls "_" coef_hsale_price_sq ".csv")</final>
    <exitCondition>ttl_aban &lt;= 0</exitCondition>
    <metric>m_TP</metric>
    <metric>m_FN</metric>
    <metric>(m_TP / (m_TP + m_FN))</metric>
    <enumeratedValueSet variable="r_neighborhood">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="coef_if_aban_in_neigbr">
      <value value="1"/>
    </enumeratedValueSet>
    <steppedValueSet variable="coef_front_size" first="-0.7" step="0.2" last="-0.3"/>
    <enumeratedValueSet variable="coef_near_amenity?">
      <value value="-0.01"/>
    </enumeratedValueSet>
    <steppedValueSet variable="coef_poverty_rate" first="0" step="0.005" last="0.01"/>
    <steppedValueSet variable="coef_house_age" first="0.04" step="0.01" last="0.07"/>
    <steppedValueSet variable="coef_n_311calls" first="0.004" step="0.004" last="0.02"/>
    <steppedValueSet variable="coef_hsale_price_sq" first="-0.05" step="0.005" last="-0.03"/>
  </experiment>
  <experiment name="sothcasticity" repetitions="50" runMetricsEveryStep="false">
    <setup>Setup
Abandon_demolition_2003_2010
start_calculation</setup>
    <go>Go</go>
    <exitCondition>ttl_aban &lt;= 0</exitCondition>
    <metric>m_TP</metric>
    <metric>m_FN</metric>
    <metric>(m_TP / (m_TP + m_FN))</metric>
  </experiment>
</experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
