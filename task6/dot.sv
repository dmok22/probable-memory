module dot(input logic clk, input logic rst_n,
                // slave (CPU-facing)
                output logic slave_waitrequest,
                input logic [3:0] slave_address,
                input logic slave_read, output logic [31:0] slave_readdata,
                input logic slave_write, input logic [31:0] slave_writedata,
                // master (SDRAM-facing)
                input logic master_waitrequest,
                output logic [31:0] master_address,
                output logic master_read, input logic [31:0] master_readdata, input logic master_readdatavalid,
                output logic master_write, output logic [31:0] master_writedata);

    // your code here
    enum{RESET,LOAD,IDLE,READ_1,STALL,READ_2,WRITE_1,WRITE_2,CALC,STALL_CALC,WRITE,WRITE_3,DONE}state;
    logic [31:0] w_addr,w_data;
    logic [31:0] i_addr,i_data;
    logic [31:0] len;
    logic [31:0] curr_s_addr;
    logic [31:0] curr_d_addr;
    logic [31:0] count;
    logic signed [31:0] sum; 
    logic signed [31:0] prod;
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
                    sum <= 32'b0;
                    prod <= 32'b0;
                    result <= 64'b0;
                end
                LOAD: begin
                    if (slave_write) begin 
                        case (slave_address) 
                            2: w_addr <= slave_writedata;
                            3: i_addr <= slave_writedata;
                            5: len <= slave_writedata;
                            0: state<=READ_1;
                            default: state<=LOAD;
                        endcase
                    end 
                end
                READ_1: begin 
                    if (!master_waitrequest && master_readdatavalid) begin
                        state<=STALL;
                        w_data <=master_readdata;
                    end else 
                        state <= READ_1;
                end
                STALL: begin 
                    if (master_readdatavalid)
                        state<=READ_2;
                end 
                READ_2: begin
                    if (!master_waitrequest && master_readdatavalid) begin
                        state<=WRITE_1;
                        i_data <= master_readdata;
                    end else 
                        state<=READ_2;
                end
                WRITE_1: begin 
                    if (!master_waitrequest)
                        state <= WRITE_2;
                    else
                        state<=WRITE_1;
                end
                WRITE_2: begin 
                    if (!master_waitrequest)
                        state <= CALC;
                    else
                        state<=WRITE_2;
                end
                CALC: begin
                        //result <= 0;
                        result <= (i_data * w_data);
                        //prod <=(i_data * w_data)[47:16];
                        //prod <= i_data+w_data;
                        //sum <= sum + [47:16](i_data*w_data);
                        state <= STALL_CALC; 
                end 
                STALL_CALC: begin 
                        prod <= result[47:16];
                        state <= WRITE;
                end 
                WRITE: begin 
                    if (!master_waitrequest) begin 
                        sum <= sum + prod;
                        if ((count+1) == len)
                            state<= WRITE_3;
                        else begin
                            count <= count + 1;
                            state<=READ_1;
                        end
                    end 
                    else
                        state<=WRITE;
                end
                WRITE_3: begin 
                    if (!master_waitrequest)
                        state <= DONE;
                    else
                        state<=WRITE_3;
                end
                
                DONE: begin
                    state<= DONE;
                    //if(slave_read && slave_address==4'b0) begin
                        //state <= ;
                        //count<= 32'b0;
                        //prod <= 32'b0;
                        //result <= 64'b0;
                        //sum <= 32'b0;
                    //end
                end 
            endcase
        end
    end 

     always_comb begin 
        slave_readdata = 32'b0;
        slave_waitrequest = 1'b0;
        master_address = 32'b0;
        master_read =  1'b0;
        master_write = 1'b0;
        master_writedata = 32'b0;
        //i_data = 32'b0;
        //w_data = 32'b0;
        //prod = 32'b0;

        case (state) 
            RESET: begin 
            end 
            LOAD: begin 
                slave_waitrequest = 1'b0;
            end
            READ_1: begin 
                    slave_waitrequest = 1'b1;
                    master_read = 1'b1;
                    master_address= w_addr + 4*count;
            end
            STALL: begin 
            end
            READ_2: begin
                    //w_data = master_readdata; 
                    slave_waitrequest = 1'b1;
                    master_read = 1'b1;
                    master_address= i_addr + 4*count;
            end  
            WRITE_1: begin
                    slave_waitrequest = 1'b1;
                    master_write = 1'b1;
                    master_address = (w_addr+64) + 4*count;
                    master_writedata = w_data;
            end 
            WRITE_2: begin 
                    slave_waitrequest = 1'b1;
                    master_write = 1'b1;
                    master_address = (i_addr+64) + 4*count;
                    master_writedata = i_data;
            end 
            CALC: begin 
                    slave_waitrequest = 1'b1;
                    //prod = (i_data * w_data) >>> 16;
            end 
            STALL_CALC: begin 
                    slave_waitrequest = 1'b1;
            end 
            WRITE: begin 
                    slave_waitrequest = 1'b1;
                    master_write = 1'b1;
                    master_address = (w_addr+128) + 4*count;
                    master_writedata = prod;
            end 
            WRITE_3: begin 
                    slave_waitrequest = 1'b1;
                    master_write = 1'b1;
                    master_address = 32'b00001001000000000000000000000000;
                    master_writedata = sum;
                    
            end 
            DONE: begin
                    slave_waitrequest = 1'b0;
                    //if(slave_read && slave_address==4'b0) begin 
                    slave_readdata=sum;
                    //end
            end     
        endcase          
     end

endmodule: dot
