// Standalone SPI TFT diagnostic. NOT a verified driver for the unknown LCD controller.
// Power-cycle the board before each test (LCD reset is not exposed on J2).
// Assumes 25 MHz clock. SPI mode 0, ~1.56 MHz (25MHz/16).
// Use -DST7789 for alternative generic ST7789 initialization.
module tft_spi_test (
    input wire clk_25m,
    output reg tft_cs = 1'b1,
    output reg tft_mosi = 1'b0,
    output reg tft_sclk = 1'b0,
    output reg tft_rs = 1'b0
);
    localparam integer WIDTH = 240;
    localparam integer HEIGHT = 320;
    localparam integer PIXELS = WIDTH * HEIGHT;
    localparam [3:0] WAIT_POWER=0, FETCH=1, SPI_LOW=2, SPI_HIGH=3,
                     NEXT_BYTE=4, WAIT_SLEEP=5, SEND_PIXELS=6, DONE=7;
    reg [3:0] state = WAIT_POWER;
    reg [23:0] delay_count = 0;
    reg [7:0] step = 0;
    reg [7:0] shift = 0;
    reg [3:0] bit_idx = 0;
    reg [3:0] divcnt = 0;
    reg [16:0] pixel_count = 0;
    reg [1:0] color_phase = 0;
    reg byte_is_data = 0;

    // Each table entry: {is_data, byte}. Command/data split is controlled by RS.
    // Standard MIPI-DCS sequence; controller-specific additions may be necessary.
    function [8:0] init_entry;
      input [7:0] idx;
      begin
        case(idx)
          0: init_entry={1'b0,8'h01}; // software reset
          1: init_entry={1'b0,8'h11}; // sleep out (delay follows)
          2: init_entry={1'b0,8'h3A}; // pixel format
          3: init_entry={1'b1,8'h55}; // RGB565
          4: init_entry={1'b0,8'h36}; // memory access control
          5: init_entry={1'b1,8'h00};
          6: init_entry={1'b0,8'h2A}; // column address 0..239
          7: init_entry={1'b1,8'h00};
          8: init_entry={1'b1,8'h00};
          9: init_entry={1'b1,8'h00};
         10: init_entry={1'b1,8'hEF};
         11: init_entry={1'b0,8'h2B}; // row address 0..319
         12: init_entry={1'b1,8'h00};
         13: init_entry={1'b1,8'h00};
         14: init_entry={1'b1,8'h01};
         15: init_entry={1'b1,8'h3F};
         16: init_entry={1'b0,8'h29}; // display on
         17: init_entry={1'b0,8'h2C}; // memory write
         default: init_entry={1'b0,8'h00};
        endcase
      end
    endfunction

    wire [8:0] init_word = init_entry(step);

    // Start one byte. Chip select remains low across command/data transactions.
    task start_byte;
      input [7:0] b;
      input data_bit;
      begin
        shift <= b;
        tft_rs <= data_bit;
        tft_mosi <= b[7];
        tft_sclk <= 0;
        tft_cs <= 0;
        bit_idx <= 7;
        divcnt <= 0;
        state <= SPI_LOW;
      end
    endtask

    always @(posedge clk_25m) begin
      case (state)
        WAIT_POWER: begin
          tft_cs <= 1;
          tft_sclk <= 0;
          if (delay_count == 24'd3749999) begin // 150 ms
            delay_count <= 0;
            state <= FETCH;
          end else delay_count <= delay_count + 1'b1;
        end
        FETCH: begin
          if (step == 8'd18) begin
            color_phase <= 0;
            pixel_count <= 0;
            state <= SEND_PIXELS;
          end else begin
            start_byte(init_word[7:0], init_word[8]);
          end
        end
        SPI_LOW: begin
          if (divcnt == 4'd7) begin
            divcnt <= 0;
            tft_sclk <= 1;
            state <= SPI_HIGH;
          end else divcnt <= divcnt + 1'b1;
        end
        SPI_HIGH: begin
          if (divcnt == 4'd7) begin
            divcnt <= 0;
            tft_sclk <= 0;
            if (bit_idx == 0) state <= NEXT_BYTE;
            else begin
              bit_idx <= bit_idx - 1'b1;
              shift <= {shift[6:0],1'b0};
              tft_mosi <= shift[6];
              state <= SPI_LOW;
            end
          end else divcnt <= divcnt + 1'b1;
        end
        NEXT_BYTE: begin
          if (step < 18) begin
            step <= step + 1'b1;
            if (step == 1) begin // 120 ms after sleep out
              delay_count <= 0;
              tft_cs <= 1;
              state <= WAIT_SLEEP;
            end else state <= FETCH;
          end else begin
            // Two bytes per RGB565 pixel; red=F800, green=07E0, blue=001F
            if (color_phase == 0) begin
              color_phase <= 1;
              start_byte(8'h00,1'b1); // low byte of RGB565 red
            end else begin
              color_phase <= 0;
              if (pixel_count == PIXELS-1) begin
                pixel_count <= 0;
                state <= DONE;
              end else begin
                pixel_count <= pixel_count + 1'b1;
                state <= SEND_PIXELS;
              end
            end
          end
        end
        WAIT_SLEEP: begin
          if (delay_count == 24'd2999999) begin
            delay_count <= 0;
            state <= FETCH;
          end else delay_count <= delay_count + 1'b1;
        end
        SEND_PIXELS: begin
          // Entire frame is red; one SPI byte at a time.
          start_byte(8'hF8,1'b1);
          color_phase <= 0;
        end
        DONE: begin
          tft_cs <= 1;
          tft_sclk <= 0;
        end
        default: state <= WAIT_POWER;
      endcase
    end
endmodule
