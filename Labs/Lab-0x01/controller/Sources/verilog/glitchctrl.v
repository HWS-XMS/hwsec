module glitchctrl (
    input [15:0]    i_width_reg,
    input [15:0]    i_delay_reg,
    input [1:0]     i_trigger_edge,
    input           i_trigger_now,
    input           i_trigger_disarm,
    input           i_trigger_ext,
    output          o_trigger_done,
    output          o_glitch,
    input           clk
);

// trigger edge configuration
localparam SOFT = 0;
localparam RISING = 1;
localparam FALLING = 2;
localparam BOTH = 3;

//  ------------------------------------------------------------------
//      Sync-in external signals
//  ------------------------------------------------------------------

localparam syncin = 3;      // optimal 2..3

reg [syncin:0] r_shiftreg_ext = 0;

// external trigger
always @ (posedge clk)
begin
    r_shiftreg_ext <= {i_trigger_ext, r_shiftreg_ext[syncin:1]};
end

reg [1:0] r_shiftreg_now = 0;   // bar minimum for edge detection

// trigger now
always @ (posedge clk)
begin
    r_shiftreg_now <= {i_trigger_now, r_shiftreg_now[1]};
end

//  ------------------------------------------------------------------
//      Edge detection
//  ------------------------------------------------------------------

// external trigger
wire w_rising_ext = (r_shiftreg_ext[1] && !r_shiftreg_ext[0]);
wire w_falling_ext = (!r_shiftreg_ext[1] && r_shiftreg_ext[0]);

// trigger now
wire w_rising_now = (r_shiftreg_now[1] && !r_shiftreg_now[0]);

//  ------------------------------------------------------------------
//      Timer
//  ------------------------------------------------------------------

// pulse width
reg [15:0] r_width_reg;
wire w_width_done = (r_width_reg == 1);

// delay width
reg [15:0] r_delay_reg;
wire w_delay_done = (r_delay_reg == 1);

//  ------------------------------------------------------------------
//      Finite State Machine
//  ------------------------------------------------------------------

// states w/ encoding
localparam IDLE  = 0;
localparam DELAY = 1;
localparam SHOT = 2;
localparam DONE = 3;
localparam STOP = 4;

reg [3:0] w_nextstate;                  // cased !!
reg [3:0] r_currentstate = IDLE;

// combinatorial, next state process
always @ (r_currentstate,
          w_rising_now, w_rising_ext, w_falling_ext,
          w_delay_done, w_width_done)
begin
    case (r_currentstate)
        IDLE:   case (i_trigger_edge)
                    // select trigger condition regarding configuration
                    SOFT:   if (w_rising_now)   // software only
                                w_nextstate = SHOT;
                            else
                                w_nextstate = r_currentstate;
                    RISING: if (w_rising_ext)   // external w/ rising edge
                                w_nextstate = DELAY;
                            else
                                w_nextstate = r_currentstate;
                    FALLING:if (w_falling_ext)  // external w/ falling edge
                                w_nextstate = DELAY;
                            else
                                w_nextstate = r_currentstate;
                    default:if (w_rising_ext || w_falling_ext) // external on both edges
                                w_nextstate = DELAY;
                            else
                                w_nextstate = r_currentstate;
                endcase
        DELAY:  if (w_delay_done)   // wait, delay configured time
                    w_nextstate = SHOT;
                else
                    w_nextstate = r_currentstate;
        SHOT:   if (w_width_done)   // shot, width time
                    w_nextstate = DONE;
                else
                    w_nextstate = r_currentstate;
        DONE:   w_nextstate = STOP; // just one clock cycle
        STOP:   if (i_trigger_disarm)
                    w_nextstate = r_currentstate; // hold as long as disarmed
                else
                    w_nextstate = IDLE; // run continously, next shot
        default: w_nextstate = IDLE; // something went wrong
    endcase
end

// registered, current state process
always @ (posedge clk)
begin
    r_currentstate <= w_nextstate;
end


//  ------------------------------------------------------------------
//      internal timer (register)
//  ------------------------------------------------------------------

// pulse width
always @ (posedge clk)
begin
    case (r_currentstate)
        IDLE:   r_width_reg <= i_width_reg;
        SHOT:   r_width_reg <= r_width_reg - 1; // count down
        default:r_width_reg <= r_width_reg;  // hold
    endcase
end

// delay width
always @ (posedge clk)
begin
    case (r_currentstate)
        IDLE:   r_delay_reg <= i_delay_reg;
        DELAY:  r_delay_reg <= r_delay_reg - 1; // count down
        default:r_delay_reg <= r_delay_reg;  // hold
    endcase
end

//  ------------------------------------------------------------------
//      glitch
//  ------------------------------------------------------------------

// just the state
assign o_glitch = (SHOT == r_currentstate);

//  ------------------------------------------------------------------
//      feed back
//  ------------------------------------------------------------------

// just the state
assign o_trigger_done = (DONE == r_currentstate);

endmodule
