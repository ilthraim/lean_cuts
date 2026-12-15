
module top_u_mul_u_FPMult_PrepModule_muxed (
    input logic clk,
    input logic rst,
    input logic[15:0] a,
    input logic[15:0] b,
    output logic Sa,
    output logic Sb,
    output logic[7:0] Ea,
    output logic[7:0] Eb,
    output logic[15:0] Mp,
    output logic[4:0] InputExc,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21
);
    wire logic ANaN;
    wire logic  ANaN_papercuts;
    assign ANaN_papercuts = pc_sel15 ? 1'b1 : (pc_sel14 ? 1'b0 : ANaN);
    wire logic BNaN;
    wire logic  BNaN_papercuts;
    assign BNaN_papercuts = pc_sel17 ? 1'b1 : (pc_sel16 ? 1'b0 : BNaN);
    wire logic AInf;
    wire logic  AInf_papercuts;
    assign AInf_papercuts = pc_sel19 ? 1'b1 : (pc_sel18 ? 1'b0 : AInf);
    wire logic BInf;
    wire logic  BInf_papercuts;
    assign BInf_papercuts = pc_sel21 ? 1'b1 : (pc_sel20 ? 1'b0 : BInf);
    assign ANaN = ((pc_sel0 ? (&(a[14:7])) :(pc_sel1 ? ( |(a[14:7])) :(&(a[14:7]) & |(a[14:7])))));
    assign BNaN = ((pc_sel2 ? (&(b[14:7])) :(pc_sel3 ? ( |(b[6:0])) :(&(b[14:7]) & |(b[6:0])))));
    assign AInf = ((pc_sel4 ? (&(a[14:7])) :(pc_sel5 ? ( ~|(a[14:7])) :(&(a[14:7]) & ~|(a[14:7])))));
    assign BInf = ((pc_sel6 ? (&(b[14:7])) :(pc_sel7 ? ( ~|(b[14:7])) :(&(b[14:7]) & ~|(b[14:7])))));
    assign InputExc = {((pc_sel8 ? (((pc_sel10 ? (((pc_sel12 ? (ANaN_papercuts) :(pc_sel13 ? ( BNaN_papercuts) :(ANaN_papercuts | BNaN_papercuts))))) :(pc_sel11 ? ( AInf_papercuts) :(((pc_sel12 ? (ANaN_papercuts) :(pc_sel13 ? ( BNaN_papercuts) :(ANaN_papercuts | BNaN_papercuts)))) | AInf_papercuts))))) :(pc_sel9 ? ( BInf_papercuts) :(((pc_sel10 ? (((pc_sel12 ? (ANaN_papercuts) :(pc_sel13 ? ( BNaN_papercuts) :(ANaN_papercuts | BNaN_papercuts))))) :(pc_sel11 ? ( AInf_papercuts) :(((pc_sel12 ? (ANaN_papercuts) :(pc_sel13 ? ( BNaN_papercuts) :(ANaN_papercuts | BNaN_papercuts)))) | AInf_papercuts)))) | BInf_papercuts)))), ANaN_papercuts, BNaN_papercuts, AInf_papercuts, BInf_papercuts};
    assign Sa = a[15];
    assign Sb = b[15];
    assign Ea = a[14:7];
    assign Eb = b[14:7];
    assign Mp = ({1'b1, a[6:0]} * {1'b1, b[6:0]});
endmodule