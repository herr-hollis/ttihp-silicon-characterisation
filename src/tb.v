`timescale 1ns/1fs
// behavioural stand-ins for the standard cells (delay set to match the SPICE run)
module sg13cmos5l_inv_1 (input A, output Y);   assign #0.0265 Y = ~A;      endmodule
module sg13cmos5l_nand2_1 (input A, input B, output Y); assign #0.0265 Y = ~(A & B); endmodule

module tb;
    reg clk = 0, rst_n = 1, ring_en = 0, gate_start = 0, byte_sel = 0;
    reg [1:0] div_sel = 0;
    wire [7:0] data; wire gate_done, div_out;
    si_core #(.GATE_CYCLES(2048)) dut (.clk(clk), .rst_n(rst_n), .ring_en(ring_en),
        .gate_start(gate_start), .div_sel(div_sel), .byte_sel(byte_sel),
        .data(data), .gate_done(gate_done), .div_out(div_out));
    always #10 clk = ~clk;   // 50 MHz

    reg [15:0] c;
    task measure(input [1:0] s);
        begin
            div_sel = s;
            @(posedge clk); gate_start = 1; @(posedge clk); @(posedge clk); gate_start = 0;
            wait (gate_done == 1);
            byte_sel = 0; #1; c[7:0] = data;
            byte_sel = 1; #1; c[15:8] = data;
            $display("div_sel=%0d count=%0d", s, c);
            @(posedge clk);
        end
    endtask

    initial begin
        #5 rst_n = 0; #100 rst_n = 1; #50 ring_en = 1; #200;
        measure(0);
        measure(1);
        measure(2);
        measure(3);
        $finish;
    end
endmodule
