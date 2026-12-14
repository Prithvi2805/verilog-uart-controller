// Receiver

module UART_RX #
 (
  parameter clks_per_bit = 8
  )
  (
    input clk,
    input rst,
    input rx,
    output reg [7:0] rx_data,
    output reg rx_done
  );
  
  reg [2:0] state;
  reg [15:0] clk_count;
  reg [2:0] bit_index;
  reg [7:0] data_reg;
  
  parameter idle = 0,
            start_bit = 1,
            data_bit = 2,
            stop_bit = 3,
            cleanup = 4;
  always @ (posedge clk or posedge rst)
    begin
      if(rst)
        begin
          state <= idle;
          clk_count <= 0;
          bit_index <= 0;
          rx_done <= 0;
          data_reg <= 0;
          rx_data <= 0;
        end
      else
        begin
          case(state)
            
            idle:
              begin
                rx_done <= 0;
                clk_count <= 0;
                bit_index <= 0;
                
                if(rx == 0)
                  state <= start_bit;
              end
            
            start_bit:
              begin
                clk_count <= 0;
                state <= data_bit;
              end
            
            data_bit:
              begin
                if(clk_count < clks_per_bit - 1)
                  clk_count <= clk_count + 1;
                else
                  begin
                    clk_count <= 0;
                    data_reg[bit_index] <= rx;
                    
                    if(bit_index < 7)
                      bit_index <= bit_index + 1;
                    else
                      begin
                        bit_index <= 0;
                        state <= stop_bit;
                      end
                  end
              end
            
            stop_bit:
              begin
                if(clk_count < clks_per_bit - 1)
                  clk_count <= clk_count + 1;
                else
                  begin
                    clk_count <= 0;
                    rx_data <= data_reg;
                    rx_done <= 1'b1;
                    state <= cleanup;
                  end
              end
            
            cleanup:
              begin
                rx_done <= 0;
                state <= idle;
              end
            default: state <= idle;
          endcase
        end
    end
endmodule
