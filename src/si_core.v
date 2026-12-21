`default_nettype none
// Ring oscillator + ripple divider + gated counter (pre-silicon draft).
// Ring: 1 NAND2 (enable) + 10 inverters = 11 stages (odd count).

module ring11 (
    input  wire en,
    output wire out
);
    wire [10:0] n;
    (* keep *) sg13cmos5l_nand2_1 u_nand (.A(en), .B(n[10]), .Y(n[0]));
    genvar i;
    generate
        for (i = 0; i < 10; i = i + 1) begin : g_inv
            (* keep *) sg13cmos5l_inv_1 u_inv (.A(n[i]), .Y(n[i+1]));
        end
    endgenerate
    assign out = n[10];
endmodule

// Ripple divide-by-2 chain: q[i] toggles at f_in / 2^(i+1)
module ro_divider (
    input  wire        in,
    input  wire        rst_n,
    output wire [11:0] q
);
    reg [11:0] r;
    always @(posedge in or negedge rst_n)
        if (!rst_n) r[0] <= 1'b0; else r[0] <= ~r[0];
    genvar i;
    generate
        for (i = 1; i < 12; i = i + 1) begin : g_div
            always @(posedge r[i-1] or negedge rst_n)
                if (!rst_n) r[i] <= 1'b0; else r[i] <= ~r[i];
        end
    endgenerate
    assign q = r;
endmodule

module si_core #(
    parameter GATE_CYCLES = 65536   // clk cycles the gate stays open
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       ring_en,
    input  wire       gate_start,   // rising edge starts a measurement
    input  wire [1:0] div_sel,      // 0:/64 1:/256 2:/1024 3:/4096
    input  wire       byte_sel,     // 0: count[7:0]  1: count[15:8]
    output wire [7:0] data,
    output wire       gate_done,
    output wire       div_out
);
    wire ring_out;
    ring11 u_ring (.en(ring_en), .out(ring_out));

    wire [11:0] q;
    ro_divider u_div (.in(ring_out), .rst_n(rst_n), .q(q));

    reg tap;
    always @(*) begin
        case (div_sel)
            2'd0: tap = q[5];
            2'd1: tap = q[7];
            2'd2: tap = q[9];
            default: tap = q[11];
        endcase
    end
    assign div_out = tap;

    // ---- gate controller (clk domain) ----
    localparam S_IDLE = 3'd0, S_CLR = 3'd1, S_GATE = 3'd2, S_SETTLE = 3'd3, S_DONE = 3'd4;
    reg [2:0]  state;
    reg [16:0] tcnt;
    reg        start_d;
    reg        gate, clr, done;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE; tcnt <= 0; start_d <= 0;
            gate <= 0; clr <= 0; done <= 0;
        end else begin
            start_d <= gate_start;
            case (state)
                S_IDLE, S_DONE: begin
                    if (gate_start & ~start_d) begin
                        state <= S_CLR; tcnt <= 0; clr <= 1; done <= 0;
                    end
                end
                S_CLR: begin                     // hold counter reset 8 cycles
                    tcnt <= tcnt + 1;
                    if (tcnt == 17'd7) begin
                        clr <= 0; gate <= 1; tcnt <= 0; state <= S_GATE;
                    end
                end
                S_GATE: begin
                    tcnt <= tcnt + 1;
                    if (tcnt == GATE_CYCLES - 1) begin
                        gate <= 0; tcnt <= 0; state <= S_SETTLE;
                    end
                end
                S_SETTLE: begin                  // let the sync flops drain
                    tcnt <= tcnt + 1;
                    if (tcnt == 17'd1023) begin
                        done <= 1; state <= S_DONE;
                    end
                end
                default: state <= S_IDLE;
            endcase
        end
    end

    // ---- counter (divided-clock domain) ----
    reg g1, g2;
    reg [15:0] cnt;
    wire cnt_rst_n = rst_n & ~clr;
    always @(posedge tap or negedge rst_n)
        if (!rst_n) begin g1 <= 0; g2 <= 0; end
        else        begin g1 <= gate; g2 <= g1; end
    always @(posedge tap or negedge cnt_rst_n)
        if (!cnt_rst_n) cnt <= 16'd0;
        else if (g2)    cnt <= cnt + 16'd1;

    assign data      = byte_sel ? cnt[15:8] : cnt[7:0];
    assign gate_done = done;
endmodule
`default_nettype wire
