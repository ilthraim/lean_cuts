
module sbd_sqrt_fp_single_mant_iterations_state_mach_muxed (
    input logic CLK,
    input logic VAL_IN,
    output logic INIT,
    output logic LSR,
    output logic ENR,
    output logic ENL,
    output logic EN_D,
    output logic DLEFT,
    output logic VAL_OUT,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28, pc_sel29, pc_sel30, pc_sel31, pc_sel32, pc_sel33, pc_sel34, pc_sel35, pc_sel36, pc_sel37, pc_sel38, pc_sel39, pc_sel40, pc_sel41, pc_sel42, pc_sel43, pc_sel44, pc_sel45, pc_sel46
);
    wire logic begPulse;
    wire logic  begPulse_papercuts;
    assign begPulse_papercuts = pc_sel40 ? 1'b1 : (pc_sel39 ? 1'b0 : begPulse);
    reg terminate;
    reg[6:0] currentState;
    wire logic[6:0] nextState;
    wire logic [6:0] nextState_papercuts;
    assign nextState_papercuts = {(pc_sel7 ? 1'b0 : nextState[6]), nextState[5:0]};
    reg[5:0] countValue;
    reg val_state_reg;
    wire logic active;
    wire logic  active_papercuts;
    assign active_papercuts = pc_sel46 ? 1'b1 : (pc_sel45 ? 1'b0 : active);
    initial begin
        currentState = 0;
        countValue = 0;
        val_state_reg = 0;
    end
    assign INIT = currentState[6];
    assign LSR = currentState[5];
    assign ENR = currentState[4];
    assign ENL = currentState[3];
    assign EN_D = currentState[2];
    assign DLEFT = currentState[1];
    assign nextState[6] = ((pc_sel9 ? (begPulse_papercuts) :(pc_sel10 ? ( ~(terminate)) :(begPulse_papercuts & ~(terminate)))));
    assign nextState[5] = currentState[4];
    assign nextState[4] = ((pc_sel11 ? (currentState[6]) :(pc_sel12 ? ( ((pc_sel13 ? (currentState[5]) :(pc_sel14 ? ( ~(terminate)) :(currentState[5] & ~(terminate)))))) :(currentState[6] | ((pc_sel13 ? (currentState[5]) :(pc_sel14 ? ( ~(terminate)) :(currentState[5] & ~(terminate)))))))));
    assign nextState[3] = ((pc_sel15 ? (currentState[6]) :(pc_sel16 ? ( ((pc_sel17 ? (currentState[5]) :(pc_sel18 ? ( ~(terminate)) :(currentState[5] & ~(terminate)))))) :(currentState[6] | ((pc_sel17 ? (currentState[5]) :(pc_sel18 ? ( ~(terminate)) :(currentState[5] & ~(terminate)))))))));
    assign nextState[2] = ((pc_sel19 ? (currentState[4]) :(pc_sel20 ? ( ((pc_sel21 ? (currentState[5]) :(pc_sel22 ? ( ~(terminate)) :(currentState[5] & ~(terminate)))))) :(currentState[4] | ((pc_sel21 ? (currentState[5]) :(pc_sel22 ? ( ~(terminate)) :(currentState[5] & ~(terminate)))))))));
    assign nextState[1] = ((pc_sel23 ? (currentState[5]) :(pc_sel24 ? ( ~(terminate)) :(currentState[5] & ~(terminate)))));
    assign nextState[0] = ((pc_sel25 ? (currentState[6]) :(pc_sel26 ? ( ((pc_sel27 ? (currentState[5]) :(pc_sel28 ? ( ~(terminate)) :(currentState[5] & ~(terminate)))))) :(currentState[6] | ((pc_sel27 ? (currentState[5]) :(pc_sel28 ? ( ~(terminate)) :(currentState[5] & ~(terminate)))))))));
    always @(posedge CLK) begin
        if ((pc_sel1 || (!pc_sel0 && (begPulse_papercuts)))) begin
            countValue <= 0;
        end
        else if ((pc_sel3 || (!pc_sel2 && (currentState[0])))) begin
            countValue <= (countValue + 1);
        end
    end
    always @(posedge CLK) begin
        currentState <= nextState_papercuts;
    end
    always @(countValue or begPulse_papercuts) begin
        if ((pc_sel5 || (!pc_sel4 && (((pc_sel29 ? ((countValue == 25)) :(pc_sel30 ? ( ~(begPulse_papercuts)) :((countValue == 25) && ~(begPulse_papercuts))))))))) begin
            terminate = 1;
        end
        else begin
            terminate = 0;
        end
    end
    always @(posedge CLK) begin
        val_state_reg <= ((pc_sel31 ? (active_papercuts) :(pc_sel32 ? ( ~(VAL_OUT)) :(active_papercuts & ~(VAL_OUT)))));
    end
    assign begPulse = ((pc_sel33 ? (VAL_IN) :(pc_sel34 ? ( ~(val_state_reg)) :(VAL_IN & ~(val_state_reg)))));
    assign active = ((pc_sel35 ? (begPulse_papercuts) :(pc_sel36 ? ( val_state_reg) :(begPulse_papercuts | val_state_reg))));
    assign VAL_OUT = ((pc_sel37 ? (terminate) :(pc_sel38 ? ( active_papercuts) :(terminate & active_papercuts))));
endmodule