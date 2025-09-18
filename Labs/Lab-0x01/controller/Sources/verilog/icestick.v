module icestick (
    output              o_tx,               // from TX to RX
    input               i_rx,               // from RX to TX
    input               i_ext,              // external trigger
    output              o_glitch,           // shot signal
    output [4:1]        o_red_led,
    output              o_green_led,
    input               clk
);

//  parameter BAUDRATE =   9_600;
//  parameter BAUDRATE =  19_200;
//  parameter BAUDRATE =  38_400;
//  parameter BAUDRATE =  57_600;
    parameter BAUDRATE = 115_200;

//  -------------------------------------------------------------------
//          all components wired together
//  -------------------------------------------------------------------

//  calculate clock divider
localparam CLKDIV = (12_000_000/BAUDRATE);

`define VERILOG_MODULE

//  ------------    receiver    ---------------------------------------

    wire [7:0]          w_data_rx;
    wire                w_valid_rx;


uart_rx #(
    .CLKDIV             (CLKDIV)
) u_rx (
    .o_data             (w_data_rx),
    .o_valid            (w_valid_rx),
    .i_rx               (i_rx),
    .clk                (clk)
);

//  ------------    transmitter ---------------------------------------

    wire [7:0]          w_data_tx;
    wire                w_valid_tx;
    wire                w_busy_tx;

uart_tx #(
    .CLKDIV             (CLKDIV)
) u_tx (
    .i_data             (w_data_tx),
    .i_valid            (w_valid_tx),
    .o_busy             (w_busy_tx),
    .o_tx               (o_tx),
    .clk                (clk)
);

//  ------------    user interface  -----------------------------------

    wire [15:0]         w_width;
    wire [15:0]         w_delay;
    wire                w_trigger_now;
    wire [1:0]          w_trigger_edge;
    wire                w_trigger_disarm;
    wire                w_trigger_done;

uart_ui u_ui (
    .i_valid_rx         (w_valid_rx),
    .i_data_reg         (w_data_rx),
    .o_valid_tx         (w_valid_tx),
    .o_data_reg         (w_data_tx),
    .i_busy             (w_busy_tx),
    .o_width_reg        (w_width),
    .o_delay_reg        (w_delay),
    .o_trigger_now      (w_trigger_now),
    .o_trigger_edge     (w_trigger_edge),
    .o_disarm           (w_trigger_disarm),
    .i_trigger_done     (w_trigger_done),
    .clk                (clk)
);

//  ------------    trigger     ---------------------------------------

glitchctrl u_glitchctrl (
    .i_width_reg        (w_width),
    .i_delay_reg        (w_delay),
    .i_trigger_edge     (w_trigger_edge),
    .i_trigger_now      (w_trigger_now),
    .i_trigger_disarm   (w_trigger_disarm),
    .i_trigger_ext      (i_ext),
    .o_trigger_done     (w_trigger_done),
    .o_glitch           (o_glitch),
    .clk                (clk)
);

//  ------------    fanche LEDs ---------------------------------------

fancyled u_fancyled (
    .i_trigger_done     (w_trigger_done),
    .i_trigger_ext      (i_ext),
    .i_trigger_edge     (w_trigger_edge),
    .i_disarm           (w_trigger_disarm),
    .o_red_led          (o_red_led),
    .o_green_led        (o_green_led),
    .clk                (clk)
);

endmodule
