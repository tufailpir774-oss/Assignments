`timescale 1ns / 1ps

module fifo_async(
    input  wire clkA, clkB, rst,
    output reg  full, empty,
    output wire wr_en, rd_en,
    output reg  [7:0] wr_data, rd_data, received_data,
    output reg  data_error
);

    reg [7:0] mem [0:63];
    reg [6:0] wbin, wgray, rbin, rgray;
    reg [6:0] rg1, rg2, wg1, wg2;

    wire [6:0] wbin_n  = wbin + wr_en;
    wire [6:0] wgray_n = (wbin_n >> 1) ^ wbin_n;
    wire [6:0] rbin_n  = rbin + rd_en;
    wire [6:0] rgray_n = (rbin_n >> 1) ^ rbin_n;

    always @(posedge clkA or posedge rst)
        if (rst) begin
            wbin <= 0; wgray <= 0; full <= 0; rg1 <= 0; rg2 <= 0;
        end else begin
            wbin  <= wbin_n;
            wgray <= wgray_n;
            rg1 <= rgray;  rg2 <= rg1;
            full <= (wgray_n == {~rg2[6:5], rg2[4:0]});
            if (wr_en) mem[wbin[5:0]] <= wr_data;
        end

    always @(posedge clkB or posedge rst)
        if (rst) begin
            rbin <= 0; rgray <= 0; empty <= 1; wg1 <= 0; wg2 <= 0; rd_data <= 0;
        end else begin
            rbin  <= rbin_n;
            rgray <= rgray_n;
            wg1 <= wgray;  wg2 <= wg1;
            empty <= (rgray_n == wg2);
            if (rd_en) rd_data <= mem[rbin[5:0]];
        end

    // WRITE FSM
    localparam W_CHECK = 1'b0, W_WRITE = 1'b1;
    reg w_state;

    assign wr_en = (w_state == W_WRITE) && !full;

    always @(posedge clkA or posedge rst)
        if (rst) begin
            w_state <= W_CHECK;
            wr_data <= 0;
        end else case (w_state)
            W_CHECK: if (!full) w_state <= W_WRITE;
            W_WRITE: if (full) w_state <= W_CHECK;
                     else begin
                         wr_data <= (wr_data == 3) ? 0 : wr_data + 1;
                         w_state <= W_CHECK;
                     end
            default: w_state <= W_CHECK;
        endcase

   //READ FSM 
    
    localparam R_CHECK = 2'd0, R_READ = 2'd1, R_CAPTURE = 2'd2;
    reg [1:0] r_state;
    reg [7:0] expected_data;

    assign rd_en = (r_state == R_READ) && !empty;

    always @(posedge clkB or posedge rst)
        if (rst) begin
            r_state <= R_CHECK;
            expected_data <= 0;
            received_data <= 0;
            data_error <= 0;
        end else case (r_state)
            R_CHECK:   if (!empty) r_state <= R_READ;
            R_READ:    if (empty) r_state <= R_CHECK;
                       else       r_state <= R_CAPTURE;
            R_CAPTURE: begin
                received_data <= rd_data;
                if (rd_data != expected_data) data_error <= 1;
                expected_data <= (expected_data == 3) ? 0 : expected_data + 1;
                r_state <= R_CHECK;
            end
            default: r_state <= R_CHECK;
        endcase

endmodule