`timescale 1ns / 1ps

module fifo_async(
    input wire clkA,
    input wire clkB,
    input wire rst,

    output reg full,
    output reg empty,

    output wire wr_en,
    output wire rd_en,

    output reg [7:0] wr_data,
    output reg [7:0] rd_data,
    output reg [7:0] received_data,

    output reg data_error
);

    // reset synchronized to each clock
    reg [1:0] rA, rB;
    always @(posedge clkA or posedge rst)
        if (rst) rA <= 2'b11; else rA <= {rA[0], 1'b0};
    always @(posedge clkB or posedge rst)
        if (rst) rB <= 2'b11; else rB <= {rB[0], 1'b0};
    wire rstA = rA[1];
    wire rstB = rB[1];

    // FIFO : 64 x 8, gray code pointers
    reg [7:0] mem [0:63];
    reg [6:0] wbin, wgray, rbin, rgray;
    reg [6:0] rgray_w1, rgray_w2;
    reg [6:0] wgray_r1, wgray_r2;

    wire [6:0] wbin_n   = wbin + ((wr_en) ? 7'd1 : 7'd0);
    wire [6:0] wgray_n  = (wbin_n >> 1) ^ wbin_n;
    wire       full_n   = (wgray_n == {~rgray_w2[6:5], rgray_w2[4:0]});

    wire [6:0] rbin_n   = rbin + ((rd_en) ? 7'd1 : 7'd0);
    wire [6:0] rgray_n  = (rbin_n >> 1) ^ rbin_n;
    wire       empty_n  = (rgray_n == wgray_r2);

    always @(posedge clkA or posedge rstA) begin
        if (rstA) begin
            wbin <= 0; wgray <= 0; full <= 1'b0;
            rgray_w1 <= 0; rgray_w2 <= 0;
        end
        else begin
            wbin  <= wbin_n;
            wgray <= wgray_n;
            full  <= full_n;
            rgray_w1 <= rgray;
            rgray_w2 <= rgray_w1;
            if (wr_en) mem[wbin[5:0]] <= wr_data;
        end
    end

    always @(posedge clkB or posedge rstB) begin
        if (rstB) begin
            rbin <= 0; rgray <= 0; empty <= 1'b1;
            wgray_r1 <= 0; wgray_r2 <= 0;
            rd_data <= 8'h00;
        end
        else begin
            rbin  <= rbin_n;
            rgray <= rgray_n;
            empty <= empty_n;
            wgray_r1 <= wgray;
            wgray_r2 <= wgray_r1;
            if (rd_en) rd_data <= mem[rbin[5:0]];
        end
    end

    // WRITE FSM
    localparam W_CHECK = 1'b0;
    localparam W_WRITE = 1'b1;

    reg w_state;

    assign wr_en = (w_state == W_WRITE) && !full;

    always @(posedge clkA or posedge rstA) begin

        if (rstA) begin
            w_state <= W_CHECK;
            wr_data <= 8'h00;
        end

        else begin

            case (w_state)

                W_CHECK: begin
                    if (!full)
                        w_state <= W_WRITE;
                end

                W_WRITE: begin
                    if (full)
                        w_state <= W_CHECK;
                    else begin
                        if (wr_data == 8'h03)
                            wr_data <= 8'h00;
                        else
                            wr_data <= wr_data + 1'b1;

                        w_state <= W_CHECK;
                    end
                end

                default:
                    w_state <= W_CHECK;

            endcase

        end

    end

    // READ FSM
    localparam R_CHECK   = 2'b00;
    localparam R_READ    = 2'b01;
    localparam R_CAPTURE = 2'b10;

    reg [1:0] r_state;
    reg [7:0] expected_data;

    assign rd_en = (r_state == R_READ) && !empty;

    always @(posedge clkB or posedge rstB) begin

        if (rstB) begin
            r_state       <= R_CHECK;
            expected_data <= 8'h00;
            received_data <= 8'h00;
            data_error    <= 1'b0;
        end

        else begin

            case (r_state)

                R_CHECK: begin
                    if (!empty)
                        r_state <= R_READ;
                end

                R_READ: begin
                    if (empty)
                        r_state <= R_CHECK;
                    else
                        r_state <= R_CAPTURE;
                end

                R_CAPTURE: begin
                    received_data <= rd_data;

                    if (rd_data != expected_data)
                        data_error <= 1'b1;

                    if (expected_data == 8'h03)
                        expected_data <= 8'h00;
                    else
                        expected_data <= expected_data + 1'b1;

                    r_state <= R_CHECK;
                end

                default:
                    r_state <= R_CHECK;

            endcase

        end

    end

endmodule