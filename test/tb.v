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
    $display(" Tiny Tapeout 4x4 Unsigned Multiplier");
    $display("=====================================");
    $display("");

    //------------------------------------------------
    // Corner Cases
    //------------------------------------------------

    ui_in = {4'd15, 4'd15};
    #1;
    $display("15 * 15 = %0d", uo_out);

    ui_in = {4'd10, 4'd7};
    #1;
    $display("10 * 7 = %0d", uo_out);

    ui_in = {4'd0, 4'd12};
    #1;
    $display("0 * 12 = %0d", uo_out);

    //------------------------------------------------
    // Exhaustive Verification
    //------------------------------------------------

    for (a = 0; a <= 15; a = a + 1) begin

      for (b = 0; b <= 15; b = b + 1) begin

        ui_in[3:0] = a[3:0];
        ui_in[7:4] = b[3:0];

        #1;

        expected = a * b;

        $display("%0d * %0d = %0d",
                 a,
                 b,
                 uo_out);

        if (uo_out !== expected[7:0]) begin

          $display("");
          $display("FAIL");
          $display("A        = %0d", a);
          $display("B        = %0d", b);
          $display("Expected = %0d", expected);
          $display("Got      = %0d", uo_out);

          $fatal(1);

        end

      end

    end

    $display("");
    $display("=====================================");
    $display("PASS: All 256 combinations verified.");
    $display("=====================================");
    $display("");

    $finish;

  end

endmodule

`default_nettype wire
