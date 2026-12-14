// Testbench
module tb;
  
  parameter clks_per_bit = 8;
  
  reg clk;
  reg rst;
  reg tx_start;
  reg [7:0] tx_data;
  
  wire tx_line;
  wire tx_done;
  wire [7:0] rx_data;
  wire rx_done;
  
  UART_TX #(.clks_per_bit(clks_per_bit)) TX (.clk(clk) , .rst(rst), .tx_start(tx_start), .tx_data(tx_data), .tx(tx_line), .tx_done(tx_done)); //TX INSTANTIATION
                                             
  UART_RX #(.clks_per_bit(clks_per_bit)) RX (.clk(clk) , .rst(rst), .rx_data(rx_data), .rx(tx_line), .rx_done(rx_done)); //RX INSTANTIATION
                                             
  //CLOCK GENERATION
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end
  
  initial begin
    rst = 1;
    tx_start = 0;
    tx_data = 8'h00;
    
    #20
    rst = 0;
    
    //SEND DATA
    @(posedge clk)
    tx_data = 8'h29;
    tx_start = 1;
    
    @(posedge clk)
    tx_start = 0;
    //WAIT FOR RECEIVER
    wait (rx_done);
    
    
    if(rx_data==tx_data)
      $display("TEST PASSED: TX = %h, RX = %h", tx_data, rx_data);
    else
      $display("TEST FAILED: TX = %h, RX = %h", tx_data, rx_data);
    
    #50
    $finish;
  end
  
  initial begin
    $dumpfile("uart.vcd");
    $dumpvars(0, tb);
  end
endmodule
