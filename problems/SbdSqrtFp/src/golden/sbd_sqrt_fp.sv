module sbd_sqrt_fp (
    input logic[31:0] D_IN,
    input logic VAL_IN,
    output logic RDY_IN,
    input logic CLK,
    output reg[31:0] D_OUT,
    output reg VAL_OUT,
    input logic RDY_OUT
);
    reg[31:0] raw_data_reg;
    reg beg_in_reg;
    reg d_rdy_reg;
    wire logic mant_out;
    reg mant_out_reg;
    wire logic[31:0] sqrt_final;
    wire logic[7:0] single_exp_off;
    wire logic[7:0] single_exp_adj;
    wire logic[7:0] single_exp_final;
    wire logic single_non_zero_exp = ~(!(raw_data_reg[30:23]));
    wire logic[23:0] single_mant_final;
    wire logic[22:0] single_mant_final_imp = single_mant_final[22:0];
    reg[23:0] single_mant_adj;
    sbd_sqrt_fp_single_exp_offset_adsu single_exp_offset_adsu (
        .A(raw_data_reg[30:23]),
        .B(8'd127),
        .ADD(1'b0),
        .C_IN(1'b1),
        .C_OUT(),
        .S(single_exp_off)
    );
    sbd_sqrt_fp_single_exp_adjust_adsu single_exp_adjust_adsu (
        .A(8'd127),
        .B({single_exp_off[7], single_exp_off[7:1]}),
        .ADD(1'b1),
        .C_IN(1'b0),
        .C_OUT(),
        .S(single_exp_adj)
    );
    assign single_exp_final = (single_exp_adj & {8{single_non_zero_exp}});
    always @(raw_data_reg or single_non_zero_exp) begin
        if (raw_data_reg[23]) begin
            single_mant_adj = {1'b0, single_non_zero_exp, raw_data_reg[22:1]};
        end
        else begin
            single_mant_adj = {single_non_zero_exp, raw_data_reg[22:0]};
        end
    end
    sbd_sqrt_fp_single_mant_iterations single_mant_iterations (
        .MANT_IN(single_mant_adj),
        .CLK(CLK),
        .VAL_IN(beg_in_reg),
        .MANT_OUT(single_mant_final),
        .VAL_OUT(mant_out)
    );
    assign sqrt_final = {raw_data_reg[31], single_exp_final, single_mant_final_imp};
    assign RDY_IN = ~(d_rdy_reg);
    wire logic beg_in = (VAL_IN & RDY_IN);
    initial begin
        D_OUT <= 0;
        VAL_OUT <= 0;
        raw_data_reg <= 0;
        beg_in_reg <= 0;
        d_rdy_reg <= 0;
        mant_out_reg <= 0;
    end
    always @(posedge CLK) begin
        if (beg_in) begin
            raw_data_reg <= D_IN;
        end
        beg_in_reg <= beg_in;
        if (mant_out) begin
            d_rdy_reg <= 0;
        end
        else if (beg_in) begin
            d_rdy_reg <= 1;
        end
        if (mant_out_reg) begin
            D_OUT <= sqrt_final;
        end
        if ((VAL_OUT && RDY_OUT)) begin
            VAL_OUT <= 0;
        end
        else if (mant_out_reg) begin
            VAL_OUT <= 1;
        end
        mant_out_reg <= mant_out;
    end
endmodule