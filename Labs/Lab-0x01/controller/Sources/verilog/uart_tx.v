module uart_tx (
    input [7:0] i_data,
    input i_valid,
    output o_busy,
    output o_tx,
    input clk
);

    parameter CLKDIV = (12_000_000/19_200);

localparam IDLE  = 0;
localparam START = 1;
localparam SEND  = 2;
localparam STOP  = 3;

reg[15:0] clk_cnt   = 0;
reg[ 7:0] tx_cnt    = 0;
reg[ 1:0] state     = IDLE;
reg[ 7:0] data_reg  = 0;


reg r_busy = 0;
reg r_tx   = 1;


always @ (posedge clk)
begin
	clk_cnt  <= clk_cnt + 1;
    r_busy   <= r_busy;
    r_tx     <= r_tx;
    data_reg <= data_reg;
    state    <= state;
    tx_cnt   <= tx_cnt;
    
    case (state)
        IDLE: // Wait for next transmission.
        begin
            r_busy <= 0;
            r_tx <= 1;
        	clk_cnt <= clk_cnt;
            if (i_valid)
            begin
                state <= START;
                data_reg <= i_data;
                r_busy <= 1;
            end
        end
        
        START: // Transmit start bit.
        begin
            r_tx <= 0;
            if (clk_cnt >= CLKDIV)
                state <= SEND;
        end
        
        SEND: // Transmit 8 data bits.
        begin
            r_tx <= data_reg[0];
            
            if (clk_cnt >= CLKDIV)
            begin
            	data_reg <= data_reg[7:1];
            	tx_cnt <= tx_cnt + 1;
            end
            	
            if (tx_cnt >= 8)
            begin
            	tx_cnt <= 0;
                state <= STOP;
            end
        end
        
        STOP: // Transmit stop bit.
        begin
            r_tx <= 1;
            if (clk_cnt >= CLKDIV)
                state <= IDLE;
        end
    endcase
    
    if (clk_cnt >= CLKDIV)
    	clk_cnt <= 0;
end

// output matching
assign o_busy = r_busy;
assign o_tx = r_tx;

endmodule
