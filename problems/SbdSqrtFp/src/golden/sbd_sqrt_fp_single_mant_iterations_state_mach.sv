
module sbd_sqrt_fp_single_mant_iterations_state_mach (
    input logic CLK,
    input logic VAL_IN,
    output logic INIT,
    output logic LSR,
    output logic ENR,
    output logic ENL,
    output logic EN_D,
    output logic DLEFT,
    output logic VAL_OUT
);
    wire logic begPulse;
    reg terminate;
    reg[6:0] currentState;
    wire logic[6:0] nextState;
    reg[5:0] countValue;
    reg val_state_reg;
    wire logic active;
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
    assign nextState[6] = (begPulse & ~(terminate));
    assign nextState[5] = currentState[4];
    assign nextState[4] = (currentState[6] | (currentState[5] & ~(terminate)));
    assign nextState[3] = (currentState[6] | (currentState[5] & ~(terminate)));
    assign nextState[2] = (currentState[4] | (currentState[5] & ~(terminate)));
    assign nextState[1] = (currentState[5] & ~(terminate));
    assign nextState[0] = (currentState[6] | (currentState[5] & ~(terminate)));
    always @(posedge CLK) begin
        if (begPulse) begin
            countValue <= 0;
        end
        else if (currentState[0]) begin
            countValue <= (countValue + 1);
        end
    end
    always @(posedge CLK) begin
        currentState <= nextState;
    end
    always @(countValue or begPulse) begin
        if (((countValue == 25) && ~(begPulse))) begin
            terminate = 1;
        end
        else begin
            terminate = 0;
        end
    end
    always @(posedge CLK) begin
        val_state_reg <= (active & ~(VAL_OUT));
    end
    assign begPulse = (VAL_IN & ~(val_state_reg));
    assign active = (begPulse | val_state_reg);
    assign VAL_OUT = (terminate & active);
endmodule