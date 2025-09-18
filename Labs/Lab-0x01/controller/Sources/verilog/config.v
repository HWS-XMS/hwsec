module config_block (
 input clk,
 input [7:0] i_data_reg,
 input i_valid_rx,
 input i_busy,
 input i_trigger_done,
 output [15:0] o_width_reg,
 output [15:0] o_delay_reg,
 output [1:0] o_trigger_edge,
 output o_trigger_now,
 output [7:0] o_data_reg,
 output o_valid_tx,
 output o_disarm
);
 // latch in
 reg [7:0] r_data_reg = 0;
 always @ (posedge clk)
 begin
     r_data_reg <= (i_valid_rx)? i_data_reg: r_data_reg;
 end
 
 // internal command code representation, shorted for case-insensitive 7-bit code
 wire [5:0] w_commandcode = {i_data_reg[6], i_data_reg[4:0]};
 
 //  ------------------------------------------------------------------
 //      Finite State Machine
 //  ------------------------------------------------------------------
 
     // states w/ encoding
     localparam IDLE     = 0;
     localparam CCMD     = 1;
     localparam CHIGH    = 2;
     localparam CLOW     = 3;
     localparam DCMD     = 4;
     localparam DHIGH    = 5;
     localparam DLOW     = 6;
     localparam TRIG     = 7;
     localparam WCMD     = 8;
     localparam WHIGH    = 9;
     localparam WLOW     = 10;
     //
     localparam RESET    = 11;
     //
     localparam BACKD    = 16;
     localparam BACKDH   = 17;
     localparam BACKDL   = 18;
     localparam BACKW    = 19;
     localparam BACKWH   = 20;
     localparam BACKWL   = 21;
     localparam BACKC    = 22;
     localparam BACKCH   = 23;
     localparam BACKCL   = 24;
     localparam BACKS    = 25;
     localparam BACKSH   = 26;
     localparam BACKSL   = 27;
     
 reg [4:0] w_nextstate;                  // cased !!
 reg [4:0] r_currentstate = IDLE;
 
 
 // combinatorial, next state process
 always @* // (r_currentstate, w_commandcode)
 begin
     case (r_currentstate)
         IDLE:   if (i_valid_rx)
                     case (w_commandcode)
                     'b1_0_0010: w_nextstate = BACKD;// 'B'
                     'b1_0_0011: w_nextstate = CCMD; // 'C'
                     'b1_0_0100: w_nextstate = DCMD; // 'D'
                     'b1_1_0011: w_nextstate = BACKS;// 'S'
                     'b1_1_0100: w_nextstate = TRIG; // 'T'
                     'b1_1_0111: w_nextstate = WCMD; // 'W'
                     'b1_1_0010: w_nextstate = RESET;// 'R'
                     default:    w_nextstate = r_currentstate; // hold
                     endcase
                 else
                     w_nextstate = r_currentstate; // hold
         WCMD:   if (i_valid_rx)
                     w_nextstate = WHIGH;
                 else
                     w_nextstate = r_currentstate; // hold
         WHIGH:  if (i_valid_rx)
                     w_nextstate = WLOW;
                 else
                     w_nextstate = r_currentstate; // hold
         WLOW:   if (i_valid_rx)
                     case (w_commandcode)
                     'b1_0_0010: w_nextstate = BACKD;// 'B'
                     'b1_0_0011: w_nextstate = CCMD; // 'C'
                     'b1_1_0011: w_nextstate = BACKS;// 'S'
                     'b1_1_0100: w_nextstate = TRIG; // 'T'
                     'b1_1_0010: w_nextstate = RESET;// 'R'
                     default:    w_nextstate = r_currentstate; // hold
                     endcase
                 else
                     w_nextstate = r_currentstate; // hold
         DCMD:   if (i_valid_rx)
                     w_nextstate = DHIGH;
                 else
                     w_nextstate = r_currentstate; // hold
         DHIGH:  if (i_valid_rx)
                     w_nextstate = DLOW;
                 else
                     w_nextstate = r_currentstate; // hold
         DLOW:   if (i_valid_rx)
                     case (w_commandcode)
                     'b1_0_0010: w_nextstate = BACKD;// 'B'
                     'b1_1_0011: w_nextstate = BACKS;// 'S'
                     'b1_1_0111: w_nextstate = WCMD; // 'W'
                     'b1_1_0010: w_nextstate = RESET;// 'R'
                     default:    w_nextstate = r_currentstate; // hold
                     endcase
                 else
                     w_nextstate = r_currentstate; // hold
         CCMD:   if (i_valid_rx)
                     w_nextstate = CHIGH;
                 else
                     w_nextstate = r_currentstate; // hold
         CHIGH:  if (i_valid_rx)
                     w_nextstate = CLOW;
                 else
                     w_nextstate = r_currentstate; // hold
         CLOW:   if (i_valid_rx)
                     case (w_commandcode)
                     'b1_0_0010: w_nextstate = BACKD;// 'B'
                     'b1_1_0011: w_nextstate = BACKS;// 'S'
                     'b1_1_0010: w_nextstate = RESET;// 'R'
                     default:    w_nextstate = r_currentstate; // hold
                     endcase
                 else
                     w_nextstate = r_currentstate; // hold
         TRIG:   if (i_valid_rx)
                     case (w_commandcode)
                     'b1_0_0010: w_nextstate = BACKD;// 'B'
                     'b1_1_0011: w_nextstate = BACKS;// 'S'
                     'b1_1_0010: w_nextstate = RESET;// 'R'
                     default:    w_nextstate = r_currentstate; // hold
                     endcase
                 else
                     w_nextstate = r_currentstate; // hold
         BACKD:  if (!i_busy)
                     w_nextstate = BACKDH;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKDH: if (!i_busy)
                     w_nextstate = BACKDL;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKDL: if (!i_busy)
                     w_nextstate = BACKW;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKW:  if (!i_busy)
                     w_nextstate = BACKWH;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKWH: if (!i_busy)
                     w_nextstate = BACKWL;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKWL: if (!i_busy)
                     w_nextstate = BACKC;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKC:  if (!i_busy)
                     w_nextstate = BACKCH;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKCH: if (!i_busy)
                     w_nextstate = BACKCL;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKCL: if (!i_busy)
                     w_nextstate = IDLE;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKS:  if (!i_busy)
                     w_nextstate = BACKSH;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKSH: if (!i_busy)
                     w_nextstate = BACKSL;
                 else
                     w_nextstate = r_currentstate; // hold
         BACKSL: if (!i_busy)
                     w_nextstate = IDLE;
                 else
                     w_nextstate = r_currentstate; // hold
         default: w_nextstate = IDLE; // something went wrong
     endcase 
 end
 
 
 // registered, current state process
 always @ (posedge clk)
 begin
     r_currentstate <= w_nextstate;
 end
 
 
 //  ------------------------------------------------------------------
 //      internal storage (register)
 //  ------------------------------------------------------------------
 
 reg [15:0] r_width_reg      = 0;
 reg [15:0] r_delay_reg      = 0;
 reg [15:0] r_config_reg     = 0;
 reg [15:0] r_shotcount_reg  = 0;
 
 // pulse width
 always @ (posedge clk)
 begin
     case (r_currentstate)
         RESET:  r_width_reg <= 0;    // clear
         WHIGH:  r_width_reg[15:8] <= r_data_reg; // get MSB
         WLOW:   r_width_reg[7:0]  <= r_data_reg;  // get LSB
         default: r_width_reg <= r_width_reg;     // hold
     endcase
 end
 
 assign o_width_reg = r_width_reg;
 
 
 // delay width
 always @ (posedge clk)
 begin
     case (r_currentstate)
         RESET:  r_delay_reg <= 0;    // clear
         DHIGH:  r_delay_reg[15:8] <= r_data_reg; // get MSB
         DLOW:   r_delay_reg[7:0]  <= r_data_reg;  // get LSB
         default: r_delay_reg <= r_delay_reg;     // hold
     endcase
 end
 
 assign o_delay_reg = r_delay_reg;
 
 
 // configuration
 always @ (posedge clk)
 begin
     if (r_config_reg[2] && i_trigger_done)
         // disarm configuration
         r_config_reg <= 0;  // clear
     else case (r_currentstate)
             RESET:  r_config_reg <= 0;   // clear
             CHIGH:  r_config_reg[15:8] <= 'd0; //r_data_reg;// get MSB
             CLOW:   r_config_reg[7:0]  <= {5'd0, r_data_reg[2:0]}; // get LSB
             default: r_config_reg <= r_config_reg;
         endcase
 end
 
 assign o_trigger_edge = r_config_reg[1:0];
 assign o_disarm = r_config_reg[2];
 
 // shot count
 always @ (posedge clk)
 begin
     if (i_trigger_done)
         r_shotcount_reg <= r_shotcount_reg + 1; // count
     else case (r_currentstate)
             RESET:  r_shotcount_reg <= 0;   // clear
             default: r_shotcount_reg <= r_shotcount_reg;
         endcase
 end
 
 //  ------------------------------------------------------------------
 //      Read Back
 //  ------------------------------------------------------------------
 
 reg w_valid_tx; // cased
 reg [7:00] w_data_reg; // cased!!
 
 // output data multiplexor
 always @ (r_currentstate, i_busy, r_delay_reg, r_width_reg, r_config_reg)
 begin
     case (r_currentstate)
         BACKD:  begin
                 w_data_reg = "D";
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKDH: begin
                 w_data_reg = r_delay_reg[15:8];
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKDL: begin
                 w_data_reg = r_delay_reg[7:0];
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKW:  begin
                 w_data_reg = "W";
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKWH: begin
                 w_data_reg = r_width_reg[15:8];
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKWL: begin
                 w_data_reg = r_width_reg[7:0];
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKC:  begin
                 w_data_reg = "C";
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKCH: begin
                 w_data_reg = r_config_reg[15:8];
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKCL: begin
                 w_data_reg = r_config_reg[7:0];
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKS:  begin
                 w_data_reg = "S";
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKSH: begin
                 w_data_reg = r_shotcount_reg[15:8];
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         BACKSL: begin
                 w_data_reg = r_shotcount_reg[7:0];
                 w_valid_tx = !i_busy;   // this becomes Mealy-like
                 end
         default:begin
                 w_data_reg = 'd0;
                 w_valid_tx = 'b0;
                 end
     endcase
 end
 
 // output matching
 assign o_data_reg = w_data_reg;
 assign o_valid_tx = w_valid_tx;
 
 //  ------------------------------------------------------------------
 //      Trigger
 //  ------------------------------------------------------------------
 
 // just the state
 assign o_trigger_now = (TRIG == r_currentstate);
endmodule
