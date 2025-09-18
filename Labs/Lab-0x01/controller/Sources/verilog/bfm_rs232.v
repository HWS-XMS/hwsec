//  ------------    UART configuration      ---------------------------

//  localparam BAUDRATE =   9_600;
//  localparam BAUDRATE =  19_200;
//  localparam BAUDRATE =  38_400;
    localparam BAUDRATE =  57_600;
//  localparam BAUDRATE = 115_200;

    localparam BAUDTIME = 1_000_000_000/BAUDRATE;

//  ------------    test case top level signals -----------------------

    localparam POLARITY = 'b1;

    reg                 r_to_rx = POLARITY;     // to RX
    wire                w_from_tx;              // from TX

//  ------------    tasks for a RS232 bus function modell

task t_bit;
    input bit;
begin
    r_to_rx = bit;
    #(BAUDTIME);
end
endtask

task t_startbit;
begin
    r_to_rx = !POLARITY;
    #(BAUDTIME);
end
endtask

task t_stopbit;
begin
    r_to_rx = POLARITY;
    #(BAUDTIME);
end
endtask

task t_8N1;
    input [7:0] data;
    integer i;
begin
    t_startbit;
    // data
    for (i=0; i<8;i=i+1)
        t_bit(data[i]);
    t_stopbit;
end
endtask
