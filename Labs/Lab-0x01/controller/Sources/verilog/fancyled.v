/*
 * This module is a nice gimmick by using  the
 *  4 LEDs (D1..D4) in Red   as a circle
 *  1 LED  (D5)     in Green as a dot in the middle
 *        =================
 * on the ICEstick Eval Kit
 *        =================
 * for the GlitchCtrl Project
 */
module fancyled (
    input i_trigger_done,
    input i_trigger_ext,
    input [1:0] i_trigger_edge,
    input i_disarm,
    output [4:1] o_red_led,
    output o_green_led,
    input clk
);

    localparam INACTIVE =  0;               // use ~0 for low-active LEDs
    localparam ACTIVE = ~INACTIVE;          // 

//  -------------------------------------------------------------------
//          rotate one LED (D1..D4) around the ring with every trigger
//  -------------------------------------------------------------------

reg [4:1] r_red_reg = INACTIVE;             // all inactive

always @ (posedge clk)
begin
    if ((INACTIVE == r_red_reg) && i_trigger_done)
        begin   // still not used, catch first trigger
        r_red_reg[1] <= ACTIVE;
        r_red_reg[4:2] <= INACTIVE;
        end
    else
        if (i_trigger_done) // already used, so rotate
            r_red_reg <= {r_red_reg[1], r_red_reg[4:2]};
        else
            r_red_reg <= r_red_reg;
end

// output matching
assign o_red_led = r_red_reg;

//  -------------------------------------------------------------------
//          toggle one LED (D5) with armed-status
//  -------------------------------------------------------------------

wire w_green_led;

always @*
begin
    if ({i_disarm, i_trigger_edge})
        w_green_led = ACTIVE;   // configured
    else
        w_green_led = INACTIVE; // not configured
end

// output matching
assign o_green_led = w_green_led;

endmodule
