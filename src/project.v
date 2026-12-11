/*
 * Copyright (c) 2024 Uri Shaked
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// Procedural 640x480 VGA rendering of the "slow days are still productive" Cinnamoroll picture.
// The artwork is a 480x480 square centred on the screen (x offset 80).
// Colour is 2 bits per channel (64 colours), so the palette is an approximation of the original.

module tt_um_w4773n_verilog2(
  input  wire [7:0] ui_in,    // Dedicated inputs
  output wire [7:0] uo_out,   // Dedicated outputs
  input  wire [7:0] uio_in,   // IOs: Input path
  output wire [7:0] uio_out,  // IOs: Output path
  output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
  input  wire       ena,      // always 1 when the design is powered, so you can ignore it
  input  wire       clk,      // clock
  input  wire       rst_n     // reset_n - low to reset
);

  // VGA signals
  wire hsync;
  wire vsync;
  wire [1:0] R;
  wire [1:0] G;
  wire [1:0] B;
  wire video_active;
  wire [9:0] pix_x;
  wire [9:0] pix_y;

  // TinyVGA PMOD
  assign uo_out = {hsync, B[0], G[0], R[0], vsync, B[1], G[1], R[1]};

  // Unused outputs assigned to 0.
  assign uio_out = 0;
  assign uio_oe  = 0;

  // Suppress unused signals warning
  wire _unused_ok = &{ena, ui_in, uio_in};

  // Frame counter: only used to make the stars twinkle
  reg [9:0] counter;

  hvsync_generator hvsync_gen(
    .clk(clk),
    .reset(~rst_n),
    .hsync(hsync),
    .vsync(vsync),
    .display_on(video_active),
    .hpos(pix_x),
    .vpos(pix_y)
  );

  // ---------------------------------------------------------------------------
  // Palette  {R,G,B}, 2 bits each
  // ---------------------------------------------------------------------------
  localparam [5:0] C_BG     = 6'b10_11_11; // pale sky blue
  localparam [5:0] C_WHITE  = 6'b11_11_11;
  localparam [5:0] C_OUT    = 6'b01_01_10; // grey-blue outline
  localparam [5:0] C_BLUE_L = 6'b10_10_11; // light periwinkle (pillow, plaid, hearts)
  localparam [5:0] C_BLUE_M = 6'b01_10_11; // medium blue (eyes, mug, tulip)
  localparam [5:0] C_TEXT   = 6'b01_01_01; // dark slate text
  localparam [5:0] C_PINK   = 6'b11_10_10; // cheeks
  localparam [5:0] C_GRAY   = 6'b10_10_10;
  localparam [5:0] C_YELLOW = 6'b11_11_01; // duck sticker
  localparam [5:0] C_GREEN  = 6'b10_11_10; // sprout
  localparam [5:0] C_CREAM  = 6'b11_11_10; // character body

  // ---------------------------------------------------------------------------
  // Helper functions
  // ---------------------------------------------------------------------------

  // Absolute difference for the ellipse lookup. All coordinates are 10-bit
  // unsigned screen coordinates, avoiding the original 32-bit signed math.
  function [9:0] absdiff10;
    input [9:0] a, b;
    begin
      absdiff10 = (a >= b) ? (a - b) : (b - a);
    end
  endfunction

  // Exact ellipse classification on the 8x8 coordinate grid used by the
  // artwork. The original quadratic equation is replaced by row thresholds.
  // This removes the multipliers and wide integer arithmetic from synthesis.
  // shape: 0=feet, 1=arms, 2=left sprout leaf, 3=right sprout leaf, 4=body.
  function [1:0] ell_lut;
    input [9:0] dx, dy;
    input [2:0] shape;
    begin
      ell_lut = 2'd0;
      case (shape)
        3'd0: begin
          case (dy)
            10'd4: begin
              if (dx <= 10'd20) ell_lut = 2'd2;
              else if (dx <= 10'd20) ell_lut = 2'd1;
            end
            default: ell_lut = 2'd0;
          endcase
        end
        3'd1: begin
          case (dy)
            10'd0: begin
              if (dx <= 10'd14) ell_lut = 2'd2;
              else if (dx <= 10'd14) ell_lut = 2'd1;
            end
            10'd8: begin
              if (dx <= 10'd10) ell_lut = 2'd2;
              else if (dx <= 10'd14) ell_lut = 2'd1;
            end
            10'd16: begin
              if (dx <= 10'd6) ell_lut = 2'd2;
              else if (dx <= 10'd10) ell_lut = 2'd1;
            end
            default: ell_lut = 2'd0;
          endcase
        end
        3'd2: begin
          case (dy)
            10'd4: begin
              if (dx <= 10'd12) ell_lut = 2'd2;
              else if (dx <= 10'd12) ell_lut = 2'd1;
            end
            default: ell_lut = 2'd0;
          endcase
        end
        3'd3: begin
          case (dy)
            10'd0: begin
              if (dx <= 10'd13) ell_lut = 2'd2;
              else if (dx <= 10'd13) ell_lut = 2'd1;
            end
            10'd8: begin
            end
            default: ell_lut = 2'd0;
          endcase
        end
        3'd4: begin
          case (dy)
            10'd4: begin
              if (dx <= 10'd92) ell_lut = 2'd2;
              else if (dx <= 10'd100) ell_lut = 2'd1;
            end
            10'd12: begin
              if (dx <= 10'd92) ell_lut = 2'd2;
              else if (dx <= 10'd100) ell_lut = 2'd1;
            end
            10'd20: begin
              if (dx <= 10'd92) ell_lut = 2'd2;
              else if (dx <= 10'd100) ell_lut = 2'd1;
            end
            10'd28: begin
              if (dx <= 10'd84) ell_lut = 2'd2;
              else if (dx <= 10'd92) ell_lut = 2'd1;
            end
            10'd36: begin
              if (dx <= 10'd84) ell_lut = 2'd2;
              else if (dx <= 10'd92) ell_lut = 2'd1;
            end
            10'd44: begin
              if (dx <= 10'd76) ell_lut = 2'd2;
              else if (dx <= 10'd84) ell_lut = 2'd1;
            end
            10'd52: begin
              if (dx <= 10'd76) ell_lut = 2'd2;
              else if (dx <= 10'd84) ell_lut = 2'd1;
            end
            10'd60: begin
              if (dx <= 10'd68) ell_lut = 2'd2;
              else if (dx <= 10'd76) ell_lut = 2'd1;
            end
            10'd68: begin
              if (dx <= 10'd52) ell_lut = 2'd2;
              else if (dx <= 10'd68) ell_lut = 2'd1;
            end
            10'd76: begin
              if (dx <= 10'd36) ell_lut = 2'd2;
              else if (dx <= 10'd52) ell_lut = 2'd1;
            end
            10'd84: begin
              if (dx <= 10'd4) ell_lut = 2'd2;
              else if (dx <= 10'd36) ell_lut = 2'd1;
            end
            default: ell_lut = 2'd0;
          endcase
        end
        default: ell_lut = 2'd0;
      endcase
    end
  endfunction

  // Rectangle [x0,x1) x [y0,y1)
  function box;
    input integer px, py, x0, y0, x1, y1;
    begin
      box = (px >= x0) && (px < x1) && (py >= y0) && (py < y1);
    end
  endfunction

  function integer iabs;
    input integer v;
    begin
      iabs = (v < 0) ? -v : v;
    end
  endfunction

  // Small 4-point star
  function star;
    input integer px, py, cx, cy;
    integer ax, ay;
    begin
      ax = iabs(px-cx);
      ay = iabs(py-cy);
      star = ((ax + ay) < 6) || (ax < 2 && ay < 10) || (ay < 2 && ax < 10);
    end
  endfunction

  // 5x5 dot
  function dot;
    input integer px, py, cx, cy;
    begin
      dot = box(px, py, cx-2, cy-2, cx+3, cy+3);
    end
  endfunction

  // 5x5 "Z" bitmap
  function zbit;
    input integer hu, hv;
    reg [4:0] r;
    begin
      case (hv)
        0: r = 5'b11111;
        1: r = 5'b00010;
        2: r = 5'b00100;
        3: r = 5'b01000;
        4: r = 5'b11111;
        default: r = 5'b0;
      endcase
      zbit = (hu >= 0 && hu < 5) ? r[4-hu] : 1'b0;
    end
  endfunction

  // 9x8 heart bitmap
  function heart;
    input integer hu, hv;
    reg [8:0] r;
    begin
      case (hv)
        0: r = 9'b011000110;
        1: r = 9'b111101111;
        2: r = 9'b111111111;
        3: r = 9'b111111111;
        4: r = 9'b011111110;
        5: r = 9'b001111100;
        6: r = 9'b000111000;
        7: r = 9'b000010000;
        default: r = 9'b0;
      endcase
      heart = (hu >= 0 && hu < 9) ? r[8-hu] : 1'b0;
    end
  endfunction

  // ---------------------------------------------------------------------------
  // 5x7 font for the characters in "slow days are still productive."
  // ---------------------------------------------------------------------------
  // codes: 0 ' ', 1 a, 2 c, 3 d, 4 e, 5 i, 6 l, 7 o, 8 p, 9 r, 10 s, 11 t,
  //        12 u, 13 v, 14 w, 15 y, 16 '.'
  function [4:0] glyph;
    input [4:0] code;
    input [2:0] row;
    reg [34:0] v;
    begin
      case (code)
        1:  v = {5'b00000,5'b00000,5'b01110,5'b00001,5'b01111,5'b10001,5'b01111}; // a
        2:  v = {5'b00000,5'b00000,5'b01110,5'b10000,5'b10000,5'b10001,5'b01110}; // c
        3:  v = {5'b00001,5'b00001,5'b01101,5'b10011,5'b10001,5'b10011,5'b01101}; // d
        4:  v = {5'b00000,5'b00000,5'b01110,5'b10001,5'b11111,5'b10000,5'b01110}; // e
        5:  v = {5'b00100,5'b00000,5'b01100,5'b00100,5'b00100,5'b00100,5'b01110}; // i
        6:  v = {5'b01100,5'b00100,5'b00100,5'b00100,5'b00100,5'b00100,5'b01110}; // l
        7:  v = {5'b00000,5'b00000,5'b01110,5'b10001,5'b10001,5'b10001,5'b01110}; // o
        8:  v = {5'b00000,5'b00000,5'b11110,5'b10001,5'b11110,5'b10000,5'b10000}; // p
        9:  v = {5'b00000,5'b00000,5'b10110,5'b11001,5'b10000,5'b10000,5'b10000}; // r
        10: v = {5'b00000,5'b00000,5'b01111,5'b10000,5'b01110,5'b00001,5'b11110}; // s
        11: v = {5'b01000,5'b01000,5'b11100,5'b01000,5'b01000,5'b01001,5'b00110}; // t
        12: v = {5'b00000,5'b00000,5'b10001,5'b10001,5'b10001,5'b10011,5'b01101}; // u
        13: v = {5'b00000,5'b00000,5'b10001,5'b10001,5'b10001,5'b01010,5'b00100}; // v
        14: v = {5'b00000,5'b00000,5'b10001,5'b10001,5'b10101,5'b10101,5'b01010}; // w
        15: v = {5'b00000,5'b00000,5'b10001,5'b10001,5'b01111,5'b00001,5'b01110}; // y
        16: v = {5'b00000,5'b00000,5'b00000,5'b00000,5'b00000,5'b00110,5'b00110}; // .
        17: v = {5'b11111,5'b00001,5'b00010,5'b00100,5'b01000,5'b10000,5'b11111}; // Z
        default: v = 35'b0;
      endcase
      glyph = v[(6-row)*5 +: 5];
    end
  endfunction

  // One 5x7 "Z" drawn at (1<<sh) scale with its top-left at (x0,y0)
  function zpix;
    input integer px, py, x0, y0, sh;
    integer u, v;
    reg [4:0] g;
    begin
      u = (px - x0) >>> sh;
      v = (py - y0) >>> sh;
      if (px < x0 || py < y0 || u > 4 || v > 6) zpix = 1'b0;
      else begin
        g = glyph(5'd17, v[2:0]);
        zpix = g[4-u];
      end
    end
  endfunction

  // "slow days"
  function [4:0] ch1;
    input [3:0] i;
    begin
      case (i)
        0: ch1 = 10; 1: ch1 = 6;  2: ch1 = 7;  3: ch1 = 14; 4: ch1 = 0;
        5: ch1 = 3;  6: ch1 = 1;  7: ch1 = 15; 8: ch1 = 10;
        default: ch1 = 0;
      endcase
    end
  endfunction

  // "are still productive."
  function [4:0] ch2;
    input [4:0] i;
    begin
      case (i)
        0: ch2 = 1;   1: ch2 = 9;   2: ch2 = 4;   3: ch2 = 0;   4: ch2 = 10;
        5: ch2 = 11;  6: ch2 = 5;   7: ch2 = 6;   8: ch2 = 6;   9: ch2 = 0;
        10: ch2 = 8;  11: ch2 = 9;  12: ch2 = 7;  13: ch2 = 3;  14: ch2 = 12;
        15: ch2 = 2;  16: ch2 = 11; 17: ch2 = 5;  18: ch2 = 13; 19: ch2 = 4;
        20: ch2 = 16;
        default: ch2 = 0;
      endcase
    end
  endfunction

  // ---------------------------------------------------------------------------
  // Text rendering (each glyph is 5x7 drawn at 2x, 16 px advance)
  // ---------------------------------------------------------------------------
  // Line 1: "slow days"            (9 chars, x 248..391, y 62..75)
  wire        in1  = (pix_x >= 10'd248) && (pix_x < 10'd392) && (pix_y >= 10'd62) && (pix_y < 10'd76);
  wire [9:0]  u1   = pix_x - 10'd248;
  wire [9:0]  v1   = pix_y - 10'd62;
  wire [2:0]  col1 = u1[3:1];
  wire [4:0]  g1   = glyph(ch1(u1[7:4]), v1[3:1]);
  wire        txt1 = in1 && (col1 < 3'd5) && g1[4-col1];

  // Line 2: "are still productive." (21 chars, x 152..487, y 89..102)
  wire        in2  = (pix_x >= 10'd152) && (pix_x < 10'd488) && (pix_y >= 10'd89) && (pix_y < 10'd103);
  wire [9:0]  u2   = pix_x - 10'd152;
  wire [9:0]  v2   = pix_y - 10'd89;
  wire [2:0]  col2 = u2[3:1];
  wire [4:0]  g2   = glyph(ch2(u2[8:4]), v2[3:1]);
  wire        txt2 = in2 && (col2 < 3'd5) && g2[4-col2];

  // ---------------------------------------------------------------------------
  // Scene
  // ---------------------------------------------------------------------------
  reg [5:0] rgb;
  integer   x, y;     // artwork coordinates (0..479 square)
  reg [1:0] e;
  integer   xq, yq;   // artwork coordinates, retained for the rectangle tests
  reg [9:0] xq_s, yq_s; // snapped screen coordinates (unsigned)

  always @* begin
    x = pix_x;
    x = x - 80;
    y = pix_y;

    rgb = C_BG;

    // ---- confetti dots ----
    if (dot(x,y,266,8)   || dot(x,y,117,125) || dot(x,y,384,198) || dot(x,y,438,165) ||
        dot(x,y,453,265) || dot(x,y,28,274)  || dot(x,y,44,370)  || dot(x,y,173,416) ||
        dot(x,y,294,457) || dot(x,y,460,56))
      rgb = C_BLUE_L;

    // ---- twinkling stars ----
    if (star(x,y,372,23) || star(x,y,69,198) || star(x,y,418,437))
      rgb = counter[5] ? C_BLUE_L : C_BLUE_M;

    // ---- hearts ----
    if (heart((x-51)  >>> 1, (y-36)  >>> 1)) rgb = C_BLUE_L;
    if (heart((x-225) >>> 1, (y-124) >>> 1)) rgb = C_BLUE_L;

    // ---- original character: pixel-art sleepy blob with a leaf sprout ----
    xq_s = (pix_x & 10'h3F8) + 10'd4;
    yq_s = (pix_y & 10'h3F8) + 10'd4;
    xq = xq_s - 10'd80;
    yq = yq_s;

    // feet
    e = ell_lut(absdiff10(xq_s,10'd280), absdiff10(yq_s,10'd352), 3'd0);
    if (e == 2) rgb = C_CREAM; else if (e == 1) rgb = C_OUT;
    e = ell_lut(absdiff10(xq_s,10'd360), absdiff10(yq_s,10'd352), 3'd0);
    if (e == 2) rgb = C_CREAM; else if (e == 1) rgb = C_OUT;

    // arms
    e = ell_lut(absdiff10(xq_s,10'd218), absdiff10(yq_s,10'd292), 3'd1);
    if (e == 2) rgb = C_CREAM; else if (e == 1) rgb = C_OUT;
    e = ell_lut(absdiff10(xq_s,10'd422), absdiff10(yq_s,10'd292), 3'd1);
    if (e == 2) rgb = C_CREAM; else if (e == 1) rgb = C_OUT;

    // sprout
    if (box(xq,yq,232,176,248,192)) rgb = C_GREEN;
    e = ell_lut(absdiff10(xq_s,10'd304), absdiff10(yq_s,10'd168), 3'd2);
    if (e != 0) rgb = C_GREEN;
    e = ell_lut(absdiff10(xq_s,10'd337), absdiff10(yq_s,10'd164), 3'd3);
    if (e != 0) rgb = C_GREEN;

    // body
    e = ell_lut(absdiff10(xq_s,10'd320), absdiff10(yq_s,10'd272), 3'd4);
    if (e == 2) rgb = C_CREAM; else if (e == 1) rgb = C_OUT;

    // sleepy face
    if (box(xq,yq,192,264,216,272)) rgb = C_TEXT;           // left closed eye
    if (box(xq,yq,264,264,288,272)) rgb = C_TEXT;           // right closed eye
    if (box(xq,yq,168,280,200,296)) rgb = C_PINK;           // left cheek
    if (box(xq,yq,280,280,312,296)) rgb = C_PINK;           // right cheek
    if (box(xq,yq,232,288,248,296)) rgb = C_OUT;            // mouth

    // floating "z z"
    if (zpix(x,y,322,150,2)) rgb = C_BLUE_M;
    if (zpix(x,y,362,118,3)) rgb = C_BLUE_M;

    // ---- text on top ----
    if (txt1 || txt2) rgb = C_TEXT;
  end

  assign R = video_active ? rgb[5:4] : 2'b00;
  assign G = video_active ? rgb[3:2] : 2'b00;
  assign B = video_active ? rgb[1:0] : 2'b00;

  always @(posedge vsync, negedge rst_n) begin
    if (~rst_n) begin
      counter <= 0;
    end else begin
      counter <= counter + 1;
    end
  end

  // Suppress unused signals warning
  wire _unused_ok_ = &{counter[9:6], counter[4:0]};

endmodule
