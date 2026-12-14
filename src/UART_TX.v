// Transmitter
module UART_TX #
  (
  parameter clks_per_bit = 8
  )
  (
    input clk,
    input rst,
    input tx_start,
    input [7:0] tx_data,
    output reg tx,
    output reg tx_done
  );
  
  reg [2:0] state;
  reg [15:0] clk_count;
  reg [2:0] bit_index;
  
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
          tx <= 1'b1;
          tx_done <= 0;
          clk_count <= 0;
          bit_index <= 0;
        end
      else
        begin
          case(state)
            
            idle:
              begin
                tx <= 1'b1;
                tx_done <= 0;
                clk_count <= 0;
                bit_index <= 0;
                
                if(tx_start)
                  state <= start_bit;
              end
            
            start_bit:
              begin
                tx <= 1'b0;
                if(clk_count < clks_per_bit - 1)
                  clk_count <= clk_count + 1;
                else
                  begin
                    clk_count <= 0;
                    state <= data_bit;
                  end
              end
            
            data_bit:
              begin
                tx <= tx_data[bit_index];
                if(clk_count < clks_per_bit - 1)
                  clk_count <= clk_count + 1;
                else
                  begin
                    clk_count <= 0;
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
                tx <= 1'b1;
                if(clk_count < clks_per_bit - 1)
                  clk_count <= clk_count + 1;
                else
                  begin
                    clk_count <= 0;
                    tx_done <= 1'b1;
                    state <= cleanup;
                  end
              end
            
            cleanup:
              begin
                tx_done <= 1'b0;
                state <= idle;
              end
            default: state <= idle;
          endcase
        end
    end
endmodule
