
module sbd_sqrt_fp_single_mant_iterations_shiftBI_muxed (
    input logic[2:0] SINLSB,
    input logic[1:0] SINMSB,
    input logic[47:0] PIN,
    input logic LOAD,
    input logic LR,
    input logic RST,
    input logic SHIFT,
    input logic CLK,
    output logic[47:0] POUT,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8
);
    reg[47:0] writeData;
    reg[47:0] readData;
    reg [47:0] readData_papercuts;
    assign readData_papercuts = {(pc_sel5 ? 1'b0 : readData[47]), readData[46:0]};
    wire logic[1:0] sel = {LOAD, LR};
    wire logic [1:0] sel_papercuts;
    assign sel_papercuts = {(pc_sel6 ? 1'b0 : sel[1]), sel[0]};
    assign POUT = readData_papercuts;
    always @(posedge CLK) begin
        if ((pc_sel1 || (!pc_sel0 && (RST)))) begin
            readData <= 0;
        end
        else if ((pc_sel3 || (!pc_sel2 && (((pc_sel7 ? (SHIFT) :(pc_sel8 ? ( LOAD) :(SHIFT | LOAD)))))))) begin
            readData <= writeData;
        end
    end
    always @(sel_papercuts or readData_papercuts or SINLSB or SINMSB or PIN) begin
        casez (sel_papercuts)
            2'b0: begin
                writeData = {readData_papercuts[44:0], SINLSB};
            end
            2'b1: begin
                writeData = {SINMSB, readData_papercuts[47:2]};
            end
            2'b1z: begin
                writeData = PIN;
            end
        endcase
    end
endmodule