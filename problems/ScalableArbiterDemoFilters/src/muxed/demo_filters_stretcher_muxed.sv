
module demo_filters_stretcher_muxed #(
    parameter logic signed[31:0] count = 0,
    parameter logic signed[31:0] high_count = 10,
    parameter logic signed[31:0] low_count = 5
) (
    input logic enable,
    input logic in,
    output reg out,
    output reg valid,
    input logic clock,
    input logic reset,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28, pc_sel29, pc_sel30, pc_sel31, pc_sel32, pc_sel33, pc_sel34, pc_sel35, pc_sel36, pc_sel37, pc_sel38, pc_sel39, pc_sel40, pc_sel41, pc_sel42, pc_sel43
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
                if ((pc_sel5 || (!pc_sel4 && (((pc_sel20 ? (number) :(pc_sel21 ? ( ((pc_sel22 ? (1) :(1 << i)))) :(number & ((pc_sel22 ? (1) :(1 << i))))))))))) begin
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
                if ((pc_sel7 || (!pc_sel6 && (((pc_sel23 ? (number) :(pc_sel24 ? ( ((pc_sel25 ? (1) :(1 << i)))) :(number & ((pc_sel25 ? (1) :(1 << i))))))))))) begin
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
            for (i = select_width; ((pc_sel26 ? ((i > 0)) :(pc_sel27 ? ( (number <= width)) :((i > 0) && (number <= width))))); i = (i - 1)) begin
                mux_sum = (mux_sum + (i * number));
                number = (number * 2);
            end
        end
    endfunction
    wire logic rising;
    wire logic  rising_papercuts;
    assign rising_papercuts = pc_sel39 ? 1'b1 : (pc_sel38 ? 1'b0 : rising);
    wire logic falling;
    wire logic  falling_papercuts;
    assign falling_papercuts = pc_sel41 ? 1'b1 : (pc_sel40 ? 1'b0 : falling);
    assign rising = ((pc_sel28 ? (~(out)) :(pc_sel29 ? ( in) :(~(out) & in))));
    assign falling = ((pc_sel30 ? (out) :(pc_sel31 ? ( ~(in)) :(out & ~(in)))));
    reg[4:0] counter;
    reg [4:0] counter_papercuts;
    assign counter_papercuts = {(pc_sel16 ? 1'b0 : counter[4]), counter[3:0]};
    reg[3:0] counter_load;
    wire logic counter_overflow;
    wire logic  counter_overflow_papercuts;
    assign counter_overflow_papercuts = pc_sel43 ? 1'b1 : (pc_sel42 ? 1'b0 : counter_overflow);
    assign counter_overflow = counter_papercuts[4];
    always @(rising_papercuts or falling_papercuts) begin if (!pc_sel18 && (({rising_papercuts, falling_papercuts} ===
            32'd2))) begin
                counter_load = -10;
            end else if (!pc_sel19 && (({rising_papercuts, falling_papercuts} ===
            32'd1))) begin
                counter_load = -5;
            end else begin
                counter_load = 4'bxxxx;
            end
    end
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            counter <= 4'b0;
        end
        else begin
            if ((pc_sel11 || (!pc_sel10 && (((pc_sel32 ? (enable) :(pc_sel33 ? ( ~(counter_overflow_papercuts)) :(enable & ~(counter_overflow_papercuts))))))))) begin
                counter <= (counter_papercuts + 1);
            end
            else if ((pc_sel13 || (!pc_sel12 && (((pc_sel34 ? (((pc_sel36 ? (rising_papercuts) :(pc_sel37 ? ( falling_papercuts) :(rising_papercuts | falling_papercuts))))) :(pc_sel35 ? ( counter_overflow_papercuts) :(((pc_sel36 ? (rising_papercuts) :(pc_sel37 ? ( falling_papercuts) :(rising_papercuts | falling_papercuts)))) & counter_overflow_papercuts)))))))) begin
                counter <= {1'b0, counter_load};
            end
        end
    end
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            out <= 1'b0;
        end
        else if ((pc_sel15 || (!pc_sel14 && (counter_overflow_papercuts)))) begin
            out <= in;
        end
    end
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            valid <= 0;
        end
        else begin
            valid <= counter_overflow_papercuts;
        end
    end
endmodule