{
  "version": "1.2",
  "package": {
    "name": "",
    "version": "",
    "description": "",
    "author": "",
    "image": ""
  },
  "design": {
    "board": "icestick",
    "graph": {
      "blocks": [
        {
          "id": "5948419c-d734-4873-9b78-3913bd3d696c",
          "type": "basic.input",
          "data": {
            "name": "CLK",
            "virtual": true,
            "pins": [
              {
                "index": "0",
                "name": "NULL",
                "value": "NULL"
              }
            ],
            "clock": false
          },
          "position": {
            "x": -104,
            "y": 64
          }
        },
        {
          "id": "b43dd2ea-f207-4ecb-88b7-c7c2e2e93918",
          "type": "basic.output",
          "data": {
            "name": "RED_LEDS",
            "virtual": true,
            "range": "[3:0]",
            "pins": [
              {
                "index": "3",
                "name": "NULL",
                "value": "NULL"
              },
              {
                "index": "2",
                "name": "NULL",
                "value": "NULL"
              },
              {
                "index": "1",
                "name": "NULL",
                "value": "NULL"
              },
              {
                "index": "0",
                "name": "NULL",
                "value": "NULL"
              }
            ]
          },
          "position": {
            "x": 880,
            "y": 144
          }
        },
        {
          "id": "d42feea8-3177-47d8-ba63-79afe3d15035",
          "type": "basic.input",
          "data": {
            "name": "TRIGGERED",
            "virtual": true,
            "pins": [
              {
                "index": "0",
                "name": "NULL",
                "value": "NULL"
              }
            ],
            "clock": false
          },
          "position": {
            "x": -104,
            "y": 168
          }
        },
        {
          "id": "957a84c2-e729-4f80-8baa-cc8a3c8fb188",
          "type": "basic.input",
          "data": {
            "name": "EXT_TRIG",
            "virtual": true,
            "pins": [
              {
                "index": "0",
                "name": "NULL",
                "value": "NULL"
              }
            ],
            "clock": false
          },
          "position": {
            "x": -104,
            "y": 272
          }
        },
        {
          "id": "8890936c-500b-413e-a5a5-b0da766661f3",
          "type": "basic.input",
          "data": {
            "name": "EDGE",
            "virtual": true,
            "range": "[1:0]",
            "pins": [
              {
                "index": "1",
                "name": "NULL",
                "value": "NULL"
              },
              {
                "index": "0",
                "name": "NULL",
                "value": "NULL"
              }
            ],
            "clock": false
          },
          "position": {
            "x": -104,
            "y": 376
          }
        },
        {
          "id": "ec797dda-ea96-4cf5-aef7-1a93aa36de5b",
          "type": "basic.output",
          "data": {
            "name": "GREEN_LED",
            "virtual": true,
            "pins": [
              {
                "index": "0",
                "name": "NULL",
                "value": "NULL"
              }
            ]
          },
          "position": {
            "x": 872,
            "y": 400
          }
        },
        {
          "id": "9ba9c10d-2d31-48e6-a01a-f4d0206f222c",
          "type": "basic.input",
          "data": {
            "name": "DISARM",
            "virtual": true,
            "pins": [
              {
                "index": "0",
                "name": "NULL",
                "value": "NULL"
              }
            ],
            "clock": false
          },
          "position": {
            "x": -104,
            "y": 480
          }
        },
        {
          "id": "ef2ea6df-71af-49fc-a848-0360598f76d0",
          "type": "basic.code",
          "data": {
            "ports": {
              "in": [
                {
                  "name": "clk"
                },
                {
                  "name": "i_trigger_done"
                },
                {
                  "name": "i_trigger_ext"
                },
                {
                  "name": "i_trigger_edge",
                  "range": "[1:0]",
                  "size": 2
                },
                {
                  "name": "i_disarm"
                }
              ],
              "out": [
                {
                  "name": "o_red_led",
                  "range": "[3:0]",
                  "size": 4
                },
                {
                  "name": "o_green_led"
                }
              ]
            },
            "params": [],
            "code": "localparam INACTIVE =  0;               // use ~0 for low-active LEDs\nlocalparam ACTIVE = ~INACTIVE;          // \n\n//  -------------------------------------------------------------------\n//          rotate one LED (D1..D4) around the ring with every trigger\n//  -------------------------------------------------------------------\n\nreg [3:0] r_red_reg = INACTIVE;             // all inactive\n\nalways @ (posedge clk)\nbegin\n    if ((INACTIVE == r_red_reg) && i_trigger_done)\n        begin   // still not used, catch first trigger\n        r_red_reg[0]    <= ACTIVE;\n        r_red_reg[3:1]  <= INACTIVE;\n        end\n    else\n        if (i_trigger_done) // already used, so rotate\n            r_red_reg <= {r_red_reg[0], r_red_reg[3:1]};\n        else\n            r_red_reg <= r_red_reg;\nend\n\n// output matching\nassign o_red_led = r_red_reg;\n\n//  -------------------------------------------------------------------\n//          toggle one LED (D5) with armed-status\n//  -------------------------------------------------------------------\n\nreg w_green_led;\n\nalways @*\nbegin\n    if ({i_disarm, i_trigger_edge})\n        w_green_led = ACTIVE;   // configured\n    else\n        w_green_led = INACTIVE; // not configured\nend\n\n// output matching\nassign o_green_led = w_green_led;"
          },
          "position": {
            "x": 128,
            "y": 48
          },
          "size": {
            "width": 608,
            "height": 512
          }
        }
      ],
      "wires": [
        {
          "source": {
            "block": "5948419c-d734-4873-9b78-3913bd3d696c",
            "port": "out"
          },
          "target": {
            "block": "ef2ea6df-71af-49fc-a848-0360598f76d0",
            "port": "clk"
          }
        },
        {
          "source": {
            "block": "d42feea8-3177-47d8-ba63-79afe3d15035",
            "port": "out"
          },
          "target": {
            "block": "ef2ea6df-71af-49fc-a848-0360598f76d0",
            "port": "i_trigger_done"
          }
        },
        {
          "source": {
            "block": "957a84c2-e729-4f80-8baa-cc8a3c8fb188",
            "port": "out"
          },
          "target": {
            "block": "ef2ea6df-71af-49fc-a848-0360598f76d0",
            "port": "i_trigger_ext"
          }
        },
        {
          "source": {
            "block": "9ba9c10d-2d31-48e6-a01a-f4d0206f222c",
            "port": "out"
          },
          "target": {
            "block": "ef2ea6df-71af-49fc-a848-0360598f76d0",
            "port": "i_disarm"
          }
        },
        {
          "source": {
            "block": "8890936c-500b-413e-a5a5-b0da766661f3",
            "port": "out"
          },
          "target": {
            "block": "ef2ea6df-71af-49fc-a848-0360598f76d0",
            "port": "i_trigger_edge"
          },
          "size": 2
        },
        {
          "source": {
            "block": "ef2ea6df-71af-49fc-a848-0360598f76d0",
            "port": "o_red_led"
          },
          "target": {
            "block": "b43dd2ea-f207-4ecb-88b7-c7c2e2e93918",
            "port": "in"
          },
          "size": 4
        },
        {
          "source": {
            "block": "ef2ea6df-71af-49fc-a848-0360598f76d0",
            "port": "o_green_led"
          },
          "target": {
            "block": "ec797dda-ea96-4cf5-aef7-1a93aa36de5b",
            "port": "in"
          }
        }
      ]
    }
  },
  "dependencies": {}
}