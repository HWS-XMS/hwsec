//  Event principles:
//
//       one clock cycle
//      |---------------|
//       _______         _______         _______
//      ||      |       ||      |       ||      |
//      ||      |       ||      |       ||      |       clk_tb
//  ____||      |_______||      |_______||      |_____
//
//                   ^ CLK_STROBE    ^ CLK_STROBE
//
//                   ^ write here    ^ write here
//                                   ^ read here
//                   |---------------|
//                    one task cycle

`include "timescale.v"

//  -------------------------------------------------------------------
//                          CONFIGURATION
//  -------------------------------------------------------------------

`define                 TIMELIMIT       10_000_000_000_000  // ns

//  ----------------    global signal   -------------------------------

`define                 CLK_PERIOD      83.333  // ns
`define                 CLK_STROBE      (0.8 * `CLK_PERIOD)
`define                 RST_PERIOD      (200 * `CLK_PERIOD)

module tc_S (
    // sorry, test cases does not have ports
);

//  ------------    global signals      -------------------------------

    reg                 clk_tb = ~0;        // start with falling edge

always @ (clk_tb)
begin
    clk_tb <= #(`CLK_PERIOD/2) ~clk_tb;
end

    reg                 rst_tb = 0;         // start inactive

initial
begin
    #1;
    // activate reset
    rst_tb <= ~0;
    rst_tb <= #(`RST_PERIOD) 0;
end


//  ------------    test case top level signals -----------------------

//  load Bus Function Modell
`include "bfm_rs232.v"

    reg                 r_ext = 0;          // external trigger
    wire                w_glitch;           // shot signal

//  ------------    toplevel    ---------------------------------------

toplevel #(
    .BAUDRATE           (BAUDRATE)
) uut (
    .o_tx               (w_from_tx),
    .i_rx               (r_to_rx),
    .i_ext              (r_ext),
    .o_glitch           (w_glitch),
    .clk                (clk_tb),
    .rst                (rst_tb)
);

//  ------------    test functionality  -------------------------------

    integer             failed = 0;         // failed test item counter

task t_initialize;
begin
    #1;
    @ (negedge rst_tb);
    @ (posedge clk_tb);
    #(`CLK_STROBE);
end
endtask


initial
begin
    t_initialize;

    // load D with 100
    t_8N1("D");
    t_8N1('d0);
    t_8N1('d100);

    // load W with 1
    t_8N1("W");
    t_8N1('d0);
    t_8N1('d1);

    // configure trigger on rising edge
    t_8N1("C");
    t_8N1('d0);
    t_8N1('d1);

    #1_000_000; // 1 ms

    // initiate external trigger and observe shot
    r_ext = 1;
    #10_000; // 100 us
    r_ext = 0;
    #10_000; // 100 us
    r_ext = 1;
    #10_000; // 100 us

    // read back shot count
    t_8N1("S");
    #1_000_000; // 1 ms

    #1;
    if (failed)
        $display("\t%m: *failed* %d times.", failed);
    else
        $display("\t%m: *well done*");
    $finish;
end

//  ------------    testbench flow control  ---------------------------

initial
begin
    $dumpfile(`DUMPFILE);
    $dumpvars;

    #(`TIMELIMIT);
    $display("\t%m: *time limit* (%t) reached.", $time);
    $finish;
end

endmodule
