`default_nettype none
`timescale 1ns / 1ps

module tb ();

  //--------------------------------------------------
  // Wave dump
  //--------------------------------------------------

  initial begin
    $dumpfile("tb.fst");
    $dumpvars(0, tb);
    #1;
  end

  //--------------------------------------------------
  // DUT Interface
  //--------------------------------------------------

  reg clk;
  reg rst_n;
  reg ena;
  reg [7:0] ui_in;
  reg [7:0] uio_in;

  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;

`ifdef GL_TEST
  wire VPWR = 1'b1;
  wire VGND = 1'b0;
`endif

  //--------------------------------------------------
  // DUT
  //--------------------------------------------------

  tt_um_bpaiz_multiplier user_project (

`ifdef GL_TEST
      .VPWR(VPWR),
      .VGND(VGND),
`endif

      .ui_in  (ui_in),
      .uo_out (uo_out),
      .uio_in (uio_in),
      .uio_out(uio_out),
      .uio_oe (uio_oe),
      .ena    (ena),
      .clk    (clk),
      .rst_n  (rst_n)
  );

  //--------------------------------------------------
  // Clock
  //--------------------------------------------------

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  //--------------------------------------------------
  // Test variables
  //--------------------------------------------------

  integer a;
  integer b;
  integer expected;

  //--------------------------------------------------
  // Test sequence
  //--------------------------------------------------

  initial begin

    ena    = 1'b1;
    rst_n  = 1'b0;
    ui_in  = 8'h00;
    uio_in = 8'h00;

    #20;
    rst_n = 1'b1;

    $display("");
    $display("=====================================");
    $display(" Tiny Tapeout 4x4 Signed Multiplier");
    $display("=====================================");

    //------------------------------------------------
    // Corner cases
    //------------------------------------------------

    ui_in = {4'b1000,4'b1000}; // -8 * -8
    #1;
    $display("-8 * -8 = %0d", $signed(uo_out));

    ui_in = {4'b0111,4'b0111}; // 7 * 7
    #1;
    $display(" 7 *  7 = %0d", $signed(uo_out));

    ui_in = {4'b1000,4'b0111}; // 7 * -8
    #1;
    $display(" 7 * -8 = %0d", $signed(uo_out));

    //------------------------------------------------
    // Exhaustive verification
    //------------------------------------------------

    for (a = -8; a <= 7; a = a + 1) begin

      for (b = -8; b <= 7; b = b + 1) begin

        ui_in[3:0] = a[3:0];
        ui_in[7:4] = b[3:0];

        #1;

        expected = a * b;

        $display(
          "A=%0d (%b) B=%0d (%b) OUT=%0d (%b)",
          a,
          ui_in[3:0],
          b,
          ui_in[7:4],
          $signed(uo_out),
          uo_out
        );

        if ($signed(uo_out) !== expected) begin

          $display("");
          $display("FAIL");
          $display("A        = %0d", a);
          $display("B        = %0d", b);
          $display("Expected = %0d", expected);
          $display("Got      = %0d", $signed(uo_out));

          $fatal(1);

        end

      end

    end

    $display("");
    $display("PASS: All 256 combinations verified.");
    $display("");

    $finish;

  end

endmodule
