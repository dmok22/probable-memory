module wordcopy(input logic clk, input logic rst_n,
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
    enum{RESET,LOAD,IDLE,READ,WRITE,DONE}state;
    logic [31:0] s_addr;
    logic [31:0] d_addr;
    logic [31:0] words;
    logic [31:0] curr_s_addr;
    logic [31:0] curr_d_addr;
    logic [31:0] count;
    logic [31:0] temp;
    //logic [31:0] temp;
    always_ff @( posedge clk ) begin 
        if(!rst_n) begin
            state<= RESET;
        end
        else begin
            case (state) 
                RESET: begin 
                    state<=LOAD;
                    d_addr <= 32'b0;
                    s_addr <= 32'b0;
                    words <= 32'b0;
                    count <= 32'b0;
                end
                LOAD: begin
                    if (slave_write) begin 
                        case (slave_address) 
                            1: d_addr <= slave_writedata;
                            2: s_addr <= slave_writedata;
                            3: words <= slave_writedata;
                            0: state<=READ;
                            default: state<=LOAD;
                        endcase
                    end 
                end
                READ: begin 
                    if (!master_waitrequest && master_readdatavalid) begin
                        state<=WRITE;
                        temp <= master_readdata;
                    end else 
                        state<= READ;
                end
                WRITE: begin
                    if (!master_waitrequest) begin 
                        if ((count+1) == words)
                            state<= DONE;
                        else begin
                            count <= count + 1;
                            state<=READ;
                        end
                    end
                    else
                        state<=WRITE;
                end 
                DONE: begin
                    if(slave_read && slave_address == 4'b0) begin
                        state <= LOAD;
                        count<= 32'b0;
                    end
                end 
            endcase
        end
    end 

     always_comb begin 
        slave_waitrequest = 1'b0;
        master_address = 32'b0;
        master_read =  1'b0;
        master_write = 1'b0;
        master_writedata = 32'b0;
        //temp = 32'b0;
        case (state) 
            RESET: begin 
            end 
            LOAD: begin 
                slave_waitrequest = 1'b0;
            end
            READ: begin 
                    slave_waitrequest = 1'b1;
                    master_read = 1'b1;
                    master_address= s_addr + 4*count;
            end

            WRITE: begin 
                    slave_waitrequest = 1'b1;
                    master_write = 1'b1;
                    master_address = d_addr+ 4*count;
                    master_writedata = temp;

            end   
            DONE: begin
                slave_waitrequest=1'b0;
            end       
        endcase          
     end

endmodule: wordcopy
