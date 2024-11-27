module tb_rtl_wordcopy();

`timescale 1ns/1ps

    // Clock and Reset
    logic clk;
    logic rst_n;

    // Avalon-MM Servant Signals (CPU-facing)
    logic slave_waitrequest;
    logic [3:0] slave_address;
    logic slave_read;
    logic [31:0] slave_readdata;
    logic slave_write;
    logic [31:0] slave_writedata;

    // Avalon-MM Master Signals (SDRAM-facing)
    logic master_waitrequest;
    logic [31:0] master_address;
    logic master_read;
    logic [31:0] master_readdata;
    logic master_write;
    logic [31:0] master_writedata;

    // Instantiate the DUT
    wordcopy dut (
        .clk(clk),
        .rst_n(rst_n),
        .slave_waitrequest(slave_waitrequest),
        .slave_address(slave_address),
        .slave_read(slave_read),
        .slave_readdata(slave_readdata),
        .slave_write(slave_write),
        .slave_writedata(slave_writedata),
        .master_waitrequest(master_waitrequest),
        .master_address(master_address),
        .master_read(master_read),
        .master_readdata(master_readdata),
        .master_write(master_write),
        .master_writedata(master_writedata)
    );

    // Mock SDRAM Memory
    logic [31:0] sdram [0:255];  // Mock 256-word SDRAM

    // SDRAM Controller Behavior
    always_ff @(posedge clk) begin
        if (master_read && !master_waitrequest) begin
            master_readdata <= sdram[master_address[9:2]]; // Byte to word addressing
        end

        if (master_write && !master_waitrequest) begin
            sdram[master_address[9:2]] <= master_writedata;
        end
    end

    // Clock Generation
    always #5 clk = ~clk;

    // Test Procedure
    initial begin
        // Initialize Signals
        clk = 0;
        rst_n = 0;
        slave_address = 0;
        slave_read = 0;
        slave_write = 0;
        slave_writedata = 0;
        master_waitrequest = 0;
        master_readdata = 0;

        // Reset
        #20;
        rst_n = 1;

        // Test Case: Copy Data from Address 0x10 to 0x20 (4 words)
        // Initialize SDRAM Source Data
        
        // Configure DMA (Source: 0x10, Destination: 0x20, Word Count: 4)
        write_slave(4'h1, 32'h10);  // Source Address
        write_slave(4'h2, 32'h20);  // Destination Address
        write_slave(4'h3, 4);       // Word Count
        write_slave(4'h0, 32'h1);   // Start Copy

        // Wait for Copy to Complete
        wait_for_completion();

        // Verify SDRAM Destination Data
        assert(sdram[8] == 32'h11111111) else $error("Data mismatch at destination 0x20");
        assert(sdram[9] == 32'h22222222) else $error("Data mismatch at destination 0x24");
        assert(sdram[10] == 32'h33333333) else $error("Data mismatch at destination 0x28");
        assert(sdram[11] == 32'h44444444) else $error("Data mismatch at destination 0x2C");

        $display("DMA Copy Test Passed!");

        $stop;
    end

    // Task: Write to Slave Interface
    task write_slave(input logic [3:0] addr, input logic [31:0] data);
        begin
            slave_address = addr;
            slave_writedata = data;
            slave_write = 1;
            @(posedge clk);
            slave_write = 0;
        end
    endtask

    // Task: Wait for Completion
    task wait_for_completion();
        begin
            slave_address = 4'h0;
            slave_read = 1;
            while (slave_waitrequest) @(posedge clk);
            slave_read = 0;
        end
    endtask

endmodule: tb_rtl_wordcopy
