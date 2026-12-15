
module sbd_sqrt_fp_single_mant_iterations_shiftLeft2 (
    input logic[1:0] SIN,
    input logic[47:0] PIN,
    input logic LOAD,
    input logic RST,
    input logic SHIFT,
    input logic CLK,
    output logic[1:0] SOUT,
    output logic[47:0] POUT
);
    reg[47:0] writeData;
    reg[47:0] readData;
    assign POUT = readData;
    assign SOUT = readData[47:46];
    always @(posedge CLK) begin
        if (RST) begin
            readData <= 0;
        end
        else if ((SHIFT | LOAD)) begin
            readData <= writeData;
        end
    end
    always @(readData or SIN or PIN or LOAD) begin
        if (LOAD) begin
            writeData = PIN;
        end
        else begin
            writeData = {readData[45:0], SIN};
        end
    end
endmodule