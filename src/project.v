/*
 * Copyright (c) 2026 Hollis Francis
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_herrhollis_si_characterisation (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);
    wire       div_out;
    wire       gate_done;
    wire [7:0] data;

    si_core core (
        .clk       (clk),
        .rst_n     (rst_n),
        .gate_start(ui_in[0]),
        .ring_en   (ui_in[1]),
        .div_sel   (ui_in[3:2]),
        .byte_sel  (ui_in[4]),
        .data      (data),
        .gate_done (gate_done),
        .div_out   (div_out)
    );

    assign uo_out  = data;
    assign uio_out = {6'b000000, div_out, gate_done};
    assign uio_oe  = 8'b00000011;

    // unused inputs
    wire _unused = &{ena, uio_in, ui_in[7:5], 1'b0};
endmodule
