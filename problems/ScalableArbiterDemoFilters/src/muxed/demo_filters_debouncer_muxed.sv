
module demo_filters_debouncer_muxed #(
    parameter logic signed[31:0] count = 0,
    parameter logic signed[31:0] high_count = 3,
    parameter logic signed[31:0] low_count = 2
) (
    input logic enable,
    input logic in,
    output reg out,
    output reg valid,
    input logic clock,
    input logic reset,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28, pc_sel29, pc_sel30, pc_sel31, pc_sel32, pc_sel33, pc_sel34, pc_sel35, pc_sel36, pc_sel37, pc_sel38, pc_sel39, pc_sel40, pc_sel41, pc_sel42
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
                if ((pc_sel5 || (!pc_sel4 && (((pc_sel21 ? (number) :(pc_sel22 ? ( ((pc_sel23 ? (1) :(1 << i)))) :(number & ((pc_sel23 ? (1) :(1 << i))))))))))) begin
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
                if ((pc_sel7 || (!pc_sel6 && (((pc_sel24 ? (number) :(pc_sel25 ? ( ((pc_sel26 ? (1) :(1 << i)))) :(number & ((pc_sel26 ? (1) :(1 << i))))))))))) begin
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
            for (i = select_width; ((pc_sel27 ? ((i > 0)) :(pc_sel28 ? ( (number <= width)) :((i > 0) && (number <= width))))); i = (i - 1)) begin
                mux_sum = (mux_sum + (i * number));
                number = (number * 2);
            end
        end
    endfunction
    reg[1:0] in_reg;
    reg [1:0] in_reg_papercuts;
    assign in_reg_papercuts = {(pc_sel16 ? 1'b0 : in_reg[1]), in_reg[0]};
    always @(posedge clock) begin
        in_reg <= {in_reg_papercuts[0], in};
    end
    wire logic rising;
    wire logic  rising_papercuts;
    assign rising_papercuts = pc_sel38 ? 1'b1 : (pc_sel37 ? 1'b0 : rising);
    wire logic falling;
    wire logic  falling_papercuts;
    assign falling_papercuts = pc_sel40 ? 1'b1 : (pc_sel39 ? 1'b0 : falling);
    assign rising = ((pc_sel29 ? (~(in_reg_papercuts[1])) :(pc_sel30 ? ( in_reg_papercuts[0]) :(~(in_reg_papercuts[1]) & in_reg_papercuts[0]))));
    assign falling = ((pc_sel31 ? (in_reg_papercuts[1]) :(pc_sel32 ? ( ~(in_reg_papercuts[0])) :(in_reg_papercuts[1] & ~(in_reg_papercuts[0])))));
    reg[2:0] counter;
    reg [2:0] counter_papercuts;
    assign counter_papercuts = {(pc_sel17 ? 1'b0 : counter[2]), counter[1:0]};
    reg[1:0] counter_load;
    wire logic counter_overflow;
    wire logic  counter_overflow_papercuts;
    assign counter_overflow_papercuts = pc_sel42 ? 1'b1 : (pc_sel41 ? 1'b0 : counter_overflow);
    assign counter_overflow = counter_papercuts[2];
    always @(rising_papercuts or falling_papercuts) begin if (!pc_sel19 && (({rising_papercuts, falling_papercuts} ===
            32'd2))) begin
                counter_load = -3;
            end else if (!pc_sel20 && (({rising_papercuts, falling_papercuts} ===
            32'd1))) begin
                counter_load = -2;
            end else begin
                counter_load = 2'bxx;
            end
    end
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            counter <= 2'b0;
        end
        else begin
            if ((pc_sel11 || (!pc_sel10 && (((pc_sel33 ? (rising_papercuts) :(pc_sel34 ? ( falling_papercuts) :(rising_papercuts | falling_papercuts)))))))) begin
                counter <= {1'b0, counter_load};
            end
            else if ((pc_sel13 || (!pc_sel12 && (((pc_sel35 ? (enable) :(pc_sel36 ? ( ~(counter_overflow_papercuts)) :(enable & ~(counter_overflow_papercuts))))))))) begin
                counter <= (counter_papercuts + 1);
            end
        end
    end
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            out <= 1'b0;
        end
        else begin
            if ((pc_sel15 || (!pc_sel14 && (counter_overflow_papercuts)))) begin
                out <= in_reg_papercuts[1];
            end
        end
    end
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            valid <= 1'b0;
        end
        else begin
            valid <= counter_overflow_papercuts;
        end
    end
endmodule