
module demo_filters_msec_pulser_muxed #(
    parameter logic signed[31:0] count = 1000,
    parameter logic signed[31:0] toggle = 0
) (
    input logic enable,
    output reg out,
    input logic clock,
    input logic reset,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28
);
    function static integer min(input integer a, input integer b);
        min = ((pc_sel1 || (!pc_sel0 && ((a < b)))) ? a : b);
    endfunction
    function static integer max(input integer a, input integer b);
        max = ((pc_sel3 || (!pc_sel2 && ((a > b)))) ? a : b);
    endfunction
    function static integer flog2(input integer number);
        integer i;
        integer count;
        begin
            flog2 = 0;
            for (i = 0; (i < 32); i = (i + 1)) begin
                if ((pc_sel5 || (!pc_sel4 && (((pc_sel17 ? (number) :(pc_sel18 ? ( ((pc_sel19 ? (1) :(1 << i)))) :(number & ((pc_sel19 ? (1) :(1 << i))))))))))) begin
                    flog2 = i;
                end
            end
        end
    endfunction
    function static integer clog2(input integer number);
        integer i;
        integer count;
        begin
            clog2 = 0;
            count = 0;
            for (i = 0; (i < 32); i = (i + 1)) begin
                if ((pc_sel7 || (!pc_sel6 && (((pc_sel20 ? (number) :(pc_sel21 ? ( ((pc_sel22 ? (1) :(1 << i)))) :(number & ((pc_sel22 ? (1) :(1 << i))))))))))) begin
                    clog2 = i;
                    count = (count + 1);
                end
            end
            if ((pc_sel9 || (!pc_sel8 && ((count > 1))))) begin
                clog2 = (clog2 + 1);
            end
        end
    endfunction
    function static integer mux_sum(input integer width, input integer select_width);
        integer i;
        integer number;
        begin
            mux_sum = 0;
            number = 1;
            for (i = select_width; ((pc_sel23 ? ((i > 0)) :(pc_sel24 ? ( (number <= width)) :((i > 0) && (number <= width))))); i = (i - 1)) begin
                mux_sum = (mux_sum + (i * number));
                number = (number * 2);
            end
        end
    endfunction
    reg[10:0] counter;
    reg [10:0] counter_papercuts;
    assign counter_papercuts = {(pc_sel16 ? 1'b0 : counter[10]), counter[9:0]};
    wire logic counter_overflow;
    wire logic  counter_overflow_papercuts;
    assign counter_overflow_papercuts = pc_sel28 ? 1'b1 : (pc_sel27 ? 1'b0 : counter_overflow);
    assign counter_overflow = counter_papercuts[10];
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            out <= 1'b0;
        end
        else begin
            if ((pc_sel11 || (!pc_sel10 && (0)))) begin
                out <= ((pc_sel25 ? (out) :(pc_sel26 ? ( counter_overflow_papercuts) :(out ^ counter_overflow_papercuts))));
            end
            else begin
                out <= counter_overflow_papercuts;
            end
        end
    end
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            counter <= 10'd1023;
        end
        else begin
            if ((pc_sel13 || (!pc_sel12 && (counter_overflow_papercuts)))) begin
                counter <= 11'd24;
            end
            else if ((pc_sel15 || (!pc_sel14 && (enable)))) begin
                counter <= (counter_papercuts + 1);
            end
        end
    end
endmodule