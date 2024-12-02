module dotopt(input logic clk, input logic rst_n,
           // slave (CPU-facing)
           output logic slave_waitrequest,
           input logic [3:0] slave_address,
           input logic slave_read, output logic [31:0] slave_readdata,
           input logic slave_write, input logic [31:0] slave_writedata,

           // master_* (SDRAM-facing): weights (anb biases for task7)
           input logic master_waitrequest,
           output logic [31:0] master_address,
           output logic master_read, input logic [31:0] master_readdata, input logic master_readdatavalid,
           output logic master_write, output logic [31:0] master_writedata,

           // master2_* (SRAM-facing to bank0 and bank1): input activations (and output activations for task7)
           input logic master2_waitrequest,
           output logic [31:0] master2_address,
           output logic master2_read, input logic [31:0] master2_readdata, input logic master2_readdatavalid,
           output logic master2_write, output logic [31:0] master2_writedata);

    // your code: you may wish to start by copying code from your "dot" module, and then add control for master2_* port
    enum{RESET,LOAD,READ_1,READ_2,CALC,ADD_CALC,DONE}state;
        logic signed [31:0] w_addr,w_data;
        logic signed [31:0] i_addr,i_data;
        logic [31:0] len;
        logic [31:0] count;
        logic signed [63:0] sum; 
        //logic signed [63:0] prod;
        logic signed [63:0] result;
        always_ff @( posedge clk ) begin 
            if(!rst_n) begin
                state<= RESET;
            end
            else begin
                case (state) 
                    RESET: begin 
                        state<=LOAD;
                        w_addr <= 32'b0;
                        i_addr <= 32'b0;
                        len <= 32'b0;
                        count <= 32'b0;
                        sum <= 64'b0;
                        //prod <= 64'b0;
                        result <= 64'b0;
                    end
                    LOAD: begin
                        if (slave_write) begin 
                            case (slave_address) 
                                2: w_addr <= slave_writedata;
                                3: i_addr <= slave_writedata;
                                5: len <= slave_writedata;
                                0: begin 
                                    state<=READ_1;
                                    count<= 32'b0;
                                    //prod <= 32'b0;
                                    result <= 64'b0;
                                    sum <= 32'b0;
                                end 
                                default: state<=LOAD;
                            endcase
                        end 
                    end
                    READ_1: begin 
                        master_read<=1'b1;
                        master_address<= w_addr + (count<<2);
                        state<=READ_2;
                    end
                    READ_2: begin
                        master2_read <= 1'b1;
                        master2_address <= i_addr + (count << 2);
                        state<=CALC;
                    end
                    CALC: begin
                        if (!master_waitrequest && master_readdatavalid) begin
                            result <= (($signed(master_readdata)*$signed(master2_readdata))+32768);
                            master_read <= 1'b0;
                            master2_read <= 1'b0;
                            state <= ADD_CALC; 
                        end
                    end 
                    ADD_CALC: begin 
                        sum<=sum+result[47:16];
                        if (count==len-1) 
                            state<=DONE;
                        else begin
                            state<=READ_1;
                            count<=count+1;
                        end
                    end
                    
                    DONE: begin 
                        master_address<=32'h0;
                        state<=LOAD;
                    end 
                                            
                endcase
            end
        end 

        always_comb begin 
            //slave_readdata = 32'b0;
            //slave_waitrequest = 1'b0;
            //master_address = 32'b0;
            //master_read =  1'b0;
            //master_write = 1'b0;
            //master_writedata = 32'b0;
            //i_data = 32'b0;
            //w_data = 32'b0;
            //prod = 32'b0;
            if (slave_read) begin 
                    //slave_waitrequest = 1'b0;
                    case (slave_address) 
                        2: slave_readdata = w_addr;
                        3: slave_readdata = i_addr;
                        5: slave_readdata = len;
                        0: slave_readdata = sum[31:0];
                        default: slave_readdata<=32'h0;
                    endcase
            end 
            else begin 
                slave_readdata=32'h0;
            end
        end
        always_comb begin 
            slave_waitrequest = 1'b0;
            case (state) 
                        RESET: slave_waitrequest = 1'b0;
                        LOAD: slave_waitrequest = 1'b0;
                        READ_1: slave_waitrequest = 1'b1;
                        READ_2: slave_waitrequest = 1'b1;
                        CALC: slave_waitrequest = 1'b1;
                        ADD_CALC: slave_waitrequest = 1'b1;
                        DONE: slave_waitrequest = 1'b0;
                        default: slave_waitrequest = 1'b0;
                    endcase
        end

endmodule: dotopt
