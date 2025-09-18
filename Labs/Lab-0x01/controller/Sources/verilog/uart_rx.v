module uart_rx (
    output [7:0] o_data,
    output o_valid,
    input i_rx,
    input clk
);

    parameter CLKDIV = (12_000_000/19_200);

localparam IDLE  = 0;
localparam DELAY = 1;
localparam READ  = 2;
localparam STOP  = 3;

reg[15:0] clk_cnt  = 0;
reg[ 7:0] rx_cnt   = 0;
reg[ 1:0] state    = IDLE;
reg[ 7:0] data_reg = 0;


reg r_valid = 0;

assign o_data  = data_reg;

always @ (posedge clk)
begin
    clk_cnt  <= clk_cnt + 1;
    r_valid  <= 0;
    data_reg <= data_reg;
    state    <= state;
    rx_cnt   <= rx_cnt;

    case (state)
        IDLE:
        begin
            clk_cnt <= 0;
            if (!i_rx)
                state <= DELAY;
        end

        DELAY:
        begin
            // Always sample in the center of each symbol.
            if (clk_cnt >= CLKDIV/2)
            begin
                clk_cnt <= 0;
                state <= READ;
            end
        end

        READ:
        begin
            if (clk_cnt >= CLKDIV)
            begin
                // Shift bit into data register.
                data_reg <= {i_rx, data_reg[7:1]};
                rx_cnt <= rx_cnt + 1;
                clk_cnt <= 0;
            end

            if (rx_cnt >= 8)
            begin
                rx_cnt <= 0;
                state <= STOP;
                r_valid <= 1;
            end
        end
        STOP:
        begin
            if (clk_cnt >= CLKDIV)
                state <= IDLE;
        end
    endcase
end

// output matching
assign o_valid = r_valid;

// for degug only
always @ (state)
begin
    if (state == IDLE)
        $display("%m: %t data: %h", $time, data_reg);
end

endmodule
