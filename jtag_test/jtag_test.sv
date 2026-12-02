module jtag_test (
    input i_tck,
    input i_tms,
    input i_tdi,
    input i_trstn,
    output logic o_tdo,
    output logic led = 1'b0
);
parameter IDCODE_VALUE = 32'hDEADBEEF;
localparam logic [4:0] ORDER_IDCODE = 5'h01;
localparam logic [4:0] ORDER_BYPASS = 5'h1F;
localparam logic [4:0] ORDER_DTMCS = 5'h10;
typedef enum logic [3:0] {
    TEST_LOGIC_RESET = 4'd0,
    RUN_TEST_IDLE    = 4'd1,
    SELECT_DR_SCAN   = 4'd2,
    CAPTURE_DR       = 4'd3,
    SHIFT_DR         = 4'd4,
    EXIT1_DR         = 4'd5,
    PAUSE_DR         = 4'd6,
    EXIT2_DR         = 4'd7,
    UPDATE_DR        = 4'd8,
    SELECT_IR_SCAN   = 4'd9,
    CAPTURE_IR       = 4'd10,
    SHIFT_IR         = 4'd11,
    EXIT1_IR         = 4'd12,
    PAUSE_IR         = 4'd13,
    EXIT2_IR         = 4'd14,
    UPDATE_IR        = 4'd15
} tap_state_t;
tap_state_t curr_state = TEST_LOGIC_RESET;
logic [4:0] r_ir_shift;
logic [4:0] r_ir;
logic [31:0] r_dr;
logic [31:0] r_dr_shift; 
logic r_bypass = 1'b0;
always_ff @(posedge i_tck)begin
    led <= 1'b1;
end
always_ff @(posedge i_tck)begin
   if(!i_trstn)begin
    curr_state <= TEST_LOGIC_RESET;
    r_ir_shift <= 5'b00001;
    r_ir <= 5'b00001;
    r_dr_shift <= 32'd0;
    r_dr <= 32'd0;
    r_bypass <= 1'b0;  
   end
   else begin 
    case(curr_state) 
        TEST_LOGIC_RESET:begin
            r_ir_shift <= 5'b00001;
            r_ir <= 5'b00001;
            if(i_tms)begin
                curr_state <= TEST_LOGIC_RESET;
            end
            else begin
                curr_state <= RUN_TEST_IDLE;
            end
        end
        RUN_TEST_IDLE:begin
           if(i_tms)begin
            curr_state <= SELECT_DR_SCAN; 
           end
           else begin
            curr_state <= RUN_TEST_IDLE;
           end
        end
        SELECT_DR_SCAN:begin
            if(i_tms)begin
                curr_state <= SELECT_IR_SCAN;
            end
            else begin
                curr_state <= CAPTURE_DR;
            end
        end
        CAPTURE_DR:begin

            if(r_ir == ORDER_IDCODE)begin
                r_dr_shift <= IDCODE_VALUE;
            end
            else begin  
                r_bypass <= 1'b0;
            end
            if(i_tms)begin
                curr_state <= EXIT1_DR;
            end
            else begin
                curr_state <= SHIFT_DR;
            end
        end
        SELECT_IR_SCAN:begin
            if(i_tms)begin
                curr_state <= TEST_LOGIC_RESET;
            end
            else begin
                curr_state <= CAPTURE_IR;
            end
        end
        CAPTURE_IR:begin
            r_ir_shift <= 5'b00001;
            if(i_tms)begin
                curr_state <= EXIT1_IR;
            end
            else begin
                curr_state <= SHIFT_IR;
            end
        end
        SHIFT_IR:begin
            r_ir_shift <= {i_tdi,r_ir_shift[4:1]};
            if(i_tms)begin
                curr_state <= EXIT1_IR;
            end
            else begin
                curr_state <= SHIFT_IR;
            end
        end
        SHIFT_DR:begin
            if(r_ir == ORDER_IDCODE)begin
                r_dr_shift <= {i_tdi,r_dr_shift[31:1]};
            end
            else begin  
                r_bypass <= i_tdi;   
            end
            if(i_tms)begin
                curr_state <= EXIT1_DR;
            end
            else begin
                curr_state <= SHIFT_DR;
            end
        end
        EXIT1_IR:begin
            if(i_tms)begin
                curr_state <= UPDATE_IR;
            end
            else begin
                curr_state <= PAUSE_IR;
            end
        end
        EXIT1_DR:begin
            if(i_tms)begin
                curr_state <= UPDATE_DR;
            end
            else begin
                curr_state <= PAUSE_DR;
            end
        end
        UPDATE_IR:begin
            r_ir <= r_ir_shift;
            curr_state <= i_tms ? SELECT_DR_SCAN : RUN_TEST_IDLE;
        end
        UPDATE_DR:begin
            r_dr <= r_dr_shift;
            curr_state <= i_tms ? SELECT_DR_SCAN : RUN_TEST_IDLE;
        end
        PAUSE_DR:begin
            if(i_tms)begin
                curr_state <= EXIT2_DR;
            end
            else begin
                curr_state <= PAUSE_DR;
            end
        end
        PAUSE_IR:begin
            if(i_tms)begin
                curr_state <= EXIT2_IR;
            end
            else begin
                curr_state <= PAUSE_IR;
            end
        end
        EXIT2_IR:begin
            if(i_tms)begin
                curr_state <= UPDATE_IR;
            end
            else begin
                curr_state <= SHIFT_IR;
            end
        end
        EXIT2_DR:begin
            if(i_tms)begin
                curr_state <= UPDATE_DR;
            end
            else begin
                curr_state <= SHIFT_DR;
            end
        end
//librelane
    endcase
   end
end

always_ff @(negedge i_tck)begin
    if(!i_trstn)begin
        o_tdo <= 1'b0;
    end
    else begin
        case(curr_state)
            SHIFT_DR:begin
                if(r_ir == ORDER_IDCODE)begin   
                    o_tdo <= r_dr_shift[0];
                end
                else begin   
                    o_tdo <= r_bypass;
                end
            end
            SHIFT_IR: o_tdo <= r_ir_shift[0];
            default:  o_tdo <= 1'b0;
        endcase
    end
end

endmodule