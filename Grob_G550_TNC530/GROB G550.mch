{
   "controller" : {
      "default" : {
         "head_info_part_id" : "head",
         "max_block_processing_speed" : 0,
         "max_normal_speed" : 45000,
         "non_tcp_rapid_interpolation_mode" : "Synchronized",
         "parts" : {
            "X" : {
               "coordinate" : 0,
               "max_normal_speed" : 65000,
               "max_rapid_speed" : 65000,
               "preference" : "negative",
               "reset" : "never",
               "restricted_max" : 400,
               "restricted_min" : -400,
               "reversed" : false,
               "tcp" : false,
               "zero_position_offset" : 0
            },
            "Y" : {
               "coordinate" : 1,
               "max_normal_speed" : 50000,
               "max_rapid_speed" : 50000,
               "preference" : "negative",
               "reset" : "never",
               "restricted_max" : 650,
               "restricted_min" : -370,
               "reversed" : false,
               "tcp" : false,
               "zero_position_offset" : 0
            },
            "Z" : {
               "coordinate" : 2,
               "max_normal_speed" : 80000,
               "max_rapid_speed" : 80000,
               "preference" : "negative",
               "reset" : "never",
               "restricted_max" : 1105,
               "restricted_min" : 85,
               "reversed" : false,
               "tcp" : false,
               "zero_position_offset" : 0
            },
            "rotary_0" : {
               "coordinate" : 0,
               "max_normal_speed" : 9000,
               "max_rapid_speed" : 9000,
               "preference" : "no preference",
               "reset" : "never",
               "restricted_max" : 45,
               "restricted_min" : -180,
               "reversed" : false,
               "tcp" : true,
               "zero_position_offset" : 0
            },
            "rotary_1" : {
               "coordinate" : 1,
               "max_normal_speed" : 18000,
               "max_rapid_speed" : 18000,
               "preference" : "no preference",
               "reset" : "never",
               "reversed" : false,
               "tcp" : true,
               "wrap_around_at_max" : 360,
               "wrap_around_at_min" : 0,
               "zero_position_offset" : 0
            }
         },
         "table_part_id" : "table",
         "tcp_rapid_interpolation_mode" : "ToolTip"
      }
   },
   "fusion" : {
      "default" : {
         "image" : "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",
         "imageAutoGenerated" : true,
         "model_urn" : "urn:adsk.wipprod:fs.file:vf.lUugpBbDQ5SjMzIe6KTz0w?version=3",
         "model_urn_kind" : "model"
      }
   },
   "general" : {
      "capabilities" : [ "milling" ],
      "description" : "GROB G550 mit G550-3D-Modell",
      "minimumRevision" : 45805,
      "model" : "G550",
      "vendor" : "GROB"
   },
   "interactions" : {
      "default" : {
         "pairs" : [
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "stock"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "fixture"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "stock"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "fixture"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "tool"
                  },
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "tool"
                  },
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "tool"
                  },
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "stock"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "fixture"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "tool"
                  },
                  {
                     "id" : "table",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "tool"
                  },
                  {
                     "id" : "table",
                     "type" : "stock"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "tool"
                  },
                  {
                     "id" : "table",
                     "type" : "fixture"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "stock"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "fixture"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "stock"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "fixture"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "stock"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "table",
                     "type" : "fixture"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "head",
                     "type" : "tool"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "head",
                     "type" : "tool"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "table",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "table",
                     "type" : "stock"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "table",
                     "type" : "fixture"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "tool"
                  },
                  {
                     "id" : "static_0",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "X",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "Z",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "Y",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "rotary_0",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "rotary_1",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "table",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "table",
                     "type" : "stock"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : [ "check_collisions" ],
               "solids" : [
                  {
                     "id" : "table",
                     "type" : "fixture"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "machine_part"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            },
            {
               "setting" : null,
               "solids" : [
                  {
                     "id" : "head",
                     "type" : "tool"
                  },
                  {
                     "id" : "static_1",
                     "type" : "machine_part"
                  }
               ]
            }
         ]
      }
   },
   "kinematics" : {
      "default" : {
         "conventions" : {
            "rotation" : "right-handed"
         },
         "parts" : [
            {
               "control" : "driven",
               "direction" : [ 0, -1, 0 ],
               "home" : 600,
               "id" : "Y",
               "max" : 650,
               "min" : -370,
               "name" : "Y",
               "parts" : [
                  {
                     "axis_of_rotation" : {
                        "direction" : [ -1, 0, 0 ],
                        "point" : [ 516.24999999999659, 85, -2.3874465757129462e-13 ]
                     },
                     "control" : "driven",
                     "id" : "rotary_0",
                     "max" : 45,
                     "min" : -180,
                     "name" : "A",
                     "offset" : [ 0, 0, 0 ],
                     "parts" : [
                        {
                           "axis_of_rotation" : {
                              "direction" : [ 0, -1, 0 ],
                              "point" : [ 0, 0, 0 ]
                           },
                           "control" : "driven",
                           "id" : "rotary_1",
                           "name" : "B",
                           "offset" : [ 0, 0, 0 ],
                           "parts" : [
                              {
                                 "attach_frame" : {
                                    "point" : [ -1.7347234754598192e-15, 0, 4.2165539045519786e-20 ],
                                    "x_direction" : [ 1, 0, 0 ],
                                    "z_direction" : [ 0, 0, 1 ]
                                 },
                                 "display_name" : "table",
                                 "id" : "table",
                                 "type" : "table"
                              }
                           ],
                           "type" : "rotary"
                        }
                     ],
                     "type" : "rotary"
                  }
               ],
               "type" : "linear"
            },
            {
               "control" : "driven",
               "direction" : [ 1, 0, 0 ],
               "id" : "X",
               "max" : 400,
               "min" : -400,
               "name" : "X",
               "parts" : [
                  {
                     "control" : "driven",
                     "direction" : [ 0, 0, 1 ],
                     "home" : 1105,
                     "id" : "Z",
                     "max" : 1105,
                     "min" : 85,
                     "name" : "Z",
                     "parts" : [
                        {
                           "attach_frame" : {
                              "point" : [ -3.836930773104541e-12, 85.000000000000284, -1.5999999974406265 ],
                              "x_direction" : [ 1, 0, 0 ],
                              "z_direction" : [ 0, 0, 1 ]
                           },
                           "display_name" : "head",
                           "id" : "head",
                           "spindle" : {
                              "max_speed" : 12000,
                              "min_speed" : 50,
                              "peak_torque" : 83,
                              "peak_torque_speed" : 6100,
                              "power" : 40
                           },
                           "tool_station" : {
                              "coolants" : [ "flood", "flood_through_tool", "through_tool" ],
                              "max_tool_diameter" : 70,
                              "max_tool_length" : 465
                           },
                           "type" : "head"
                        }
                     ],
                     "type" : "linear"
                  }
               ],
               "type" : "linear"
            },
            {
               "display_name" : "static_0",
               "id" : "static_0",
               "type" : "static"
            },
            {
               "display_name" : "Enclosure",
               "id" : "static_1",
               "type" : "static"
            }
         ],
         "units" : {
            "angle" : "degrees",
            "length" : "mm"
         }
      }
   },
   "machining" : {
      "default" : {
         "feedrate_ratio" : 1,
         "tool_change_time" : 2.7000000476837158
      }
   },
   "multiaxis" : {
      "default" : {
         "compensate_tool_length" : true,
         "feedrate" : {
            "BPW_ratio" : 1,
            "max_feedrate" : 9999.9899999999998,
            "method" : "FPM",
            "output_tolerance" : 0.5,
            "type" : "combination"
         },
         "retract_and_reconfigure" : {
            "enabled" : true,
            "retract_preference" : "RetractAtApex",
            "rewind_preference" : "RewindAtLinear",
            "rewind_strategy" : "MinimizeRewinds",
            "safe_plunge_feedrate" : 250,
            "safe_retract_distance" : 25,
            "safe_retract_feedrate" : 500,
            "stock_expansion" : [ 2.5, 2.5, 2.5 ]
         },
         "singularity" : {
            "adjust" : true,
            "angle" : 0.17453292519943295,
            "cone" : 0.05235987755982989,
            "linearization_tolerance" : 0.040000000000000001,
            "method" : "rotary",
            "tolerance" : 0.040000000000000001
         },
         "use_tilted_workplane" : true,
         "virtual_tool_tip" : false
      }
   },
   "post" : {
      "default" : {
         "path" : "cloud://Grob_G550_TNC530.cps"
      }
   },
   "tooling" : {
      "default" : {
         "has_tool_changer" : true,
         "number_of_tools" : 60,
         "supports_tool_preload" : true
      }
   }
}

