`timescale 1ns/1ps
module probe;
  localparam N = 4;
  logic clk;
  logic [15:0] control;
  logic [N-1:0] datain;
  logic [3:0] flags;
  logic [N-1:0] dataout;

  datapath #(N) dut (.clk(clk), .control(control), .datain(datain), .flags(flags), .dataout(dataout));

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    datain = 0; control = 0; #1;
    control = 16'b000_0000_001_000_000; datain = 4'd5; #10;
    $display("t1 control=%b FSel=%b HSel=%b A=%b B=%b D=%b MD=%b LE=%b busA=%d busB=%d full=%b dataout=%d func=%d mux=%d", control, dut.F_sel, dut.H_sel, dut.A_sel, dut.B_sel, dut.D_sel, dut.MD_select, dut.Load_Enable, dut.bus_A, dut.bus_B, dut.FS, dataout, dut.func_out, dut.mux_D_out);
    control = 16'b000_0000_010_000_000; datain = 4'd3; #10;
    $display("t2 control=%b FSel=%b HSel=%b A=%b B=%b D=%b MD=%b LE=%b busA=%d busB=%d full=%b dataout=%d func=%d mux=%d", control, dut.F_sel, dut.H_sel, dut.A_sel, dut.B_sel, dut.D_sel, dut.MD_select, dut.Load_Enable, dut.bus_A, dut.bus_B, dut.FS, dataout, dut.func_out, dut.mux_D_out);
    control = 16'b000_0010_011_010_001; #10;
    $display("t3 control=%b FSel=%b HSel=%b A=%b B=%b D=%b MD=%b LE=%b busA=%d busB=%d full=%b dataout=%d func=%d mux=%d", control, dut.F_sel, dut.H_sel, dut.A_sel, dut.B_sel, dut.D_sel, dut.MD_select, dut.Load_Enable, dut.bus_A, dut.bus_B, dut.FS, dataout, dut.func_out, dut.mux_D_out);
    $finish;
  end
endmodule
