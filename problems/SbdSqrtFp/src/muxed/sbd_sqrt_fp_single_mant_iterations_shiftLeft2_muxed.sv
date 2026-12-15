
module sbd_sqrt_fp_single_mant_iterations_shiftLeft2_muxed (
    input logic[1:0] SIN,
    input logic[47:0] PIN,
    input logic LOAD,
    input logic RST,
    input logic SHIFT,
    input logic CLK,
    output logic[1:0] SOUT,
    output logic[47:0] POUT,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9
);
    reg[47:0] writeData;
    reg[47:0] readData;
    reg [47:0] readData_papercuts;
    assign readData_papercuts = {(pc_sel7 ? 1'b0 : readData[47]), readData[46:0]};
    assign POUT = readData_papercuts;
    assign SOUT = readData_papercuts[47:46];
    always @(posedge CLK) begin
        if ((pc_sel1 || (!pc_sel0 && (RST)))) begin
            readData <= 0;
        end
        else if ((pc_sel3 || (!pc_sel2 && (((pc_sel8 ? (SHIFT) :(pc_sel9 ? ( LOAD) :(SHIFT | LOAD)))))))) begin
            readData <= writeData;
        end
    end
    always @(readData_papercuts or SIN or PIN or LOAD) begin
        if ((pc_sel5 || (!pc_sel4 && (LOAD)))) begin
            writeData = PIN;
        end
        else begin
            writeData = {readData_papercuts[45:0], SIN};
        end
    end
endmodule