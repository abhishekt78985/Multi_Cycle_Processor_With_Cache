
module cache(
    input wire [8:0] a,           // Address input from processor
    input wire [31:0] d,          // Data input from processor
    input wire clk,               // Clock input
    input wire we,                // Write enable from processor
    output wire [31:0] spo,       // Data output to processor
    
    // Memory interface
    output wire [8:0] mem_addr,   // Address to memory
    output wire [31:0] mem_data_in, // Data to memory
    input wire [31:0] mem_data_out, // Data from memory
    output wire mem_write         // Write enable to memory
);
    // Cache parameters
    parameter CACHE_SIZE = 16;       // Number of cache lines
    parameter CACHE_LINE_SIZE = 32;  // Cache line size in bits (one word)
    parameter INDEX_BITS = 4;        // log2(CACHE_SIZE)
    parameter TAG_BITS = 5;          // Address bits - INDEX_BITS
    
    // Cache storage
    reg [CACHE_LINE_SIZE-1:0] cache_data [0:CACHE_SIZE-1];
    reg [TAG_BITS-1:0] cache_tags [0:CACHE_SIZE-1];
    reg cache_valid [0:CACHE_SIZE-1];
    reg cache_dirty [0:CACHE_SIZE-1]; // Added dirty bits
    
    // Extract address components
    wire [TAG_BITS-1:0] tag = a[8:INDEX_BITS];
    wire [INDEX_BITS-1:0] index = a[INDEX_BITS-1:0];
    
    // Hit detection
    wire cache_hit = cache_valid[index] && (cache_tags[index] == tag);
    
    // Track the previous address for write-back
    reg [8:0] prev_addr;
    reg [TAG_BITS-1:0] prev_tag;
    reg [INDEX_BITS-1:0] prev_index;
    reg prev_dirty;
    reg [31:0] prev_data;
    
    // Write-back control
    wire needs_write_back = cache_valid[index] && cache_dirty[index] && !cache_hit && (cache_tags[index] != tag);
    wire do_write_back = prev_dirty;
    
    // Memory interface connections
    assign mem_addr = do_write_back ? {prev_tag, prev_index} : a;
    assign mem_data_in = do_write_back ? prev_data : d;
    assign mem_write = do_write_back ? 1'b1 : (we && !cache_hit);
    
    // Output data selection
    assign spo = cache_hit ? cache_data[index] : mem_data_out;
    
    // Cache update logic
    integer i;
    initial begin
        for (i = 0; i < CACHE_SIZE; i = i + 1) begin
            cache_valid[i] = 1'b0;
            cache_dirty[i] = 1'b0;
        end
        prev_dirty = 1'b0;
    end
    
    always @(posedge clk) begin
        // Handle write-back scheduling
        if (needs_write_back) begin
            // Save info for the line that needs write-back
            prev_tag <= cache_tags[index];
            prev_index <= index;
            prev_data <= cache_data[index];
            prev_dirty <= 1'b1;
        end else begin
            prev_dirty <= 1'b0;
        end
        
        // Update cache based on current operation
        if (we) begin
            if (cache_hit) begin
                // Write hit: just update cache and mark dirty
                cache_data[index] <= d;
                cache_dirty[index] <= 1'b1;
            end else begin
                // Write miss: update cache with the new data if no pending write-back
                if (!needs_write_back) begin
                    cache_data[index] <= d;
                    cache_tags[index] <= tag;
                    cache_valid[index] <= 1'b1;
                    cache_dirty[index] <= 1'b1;
                end
            end
        end else if (!cache_hit) begin
            // Read miss: update cache with memory data if no pending write-back
            if (!needs_write_back) begin
                cache_data[index] <= mem_data_out;
                cache_tags[index] <= tag;
                cache_valid[index] <= 1'b1;
                cache_dirty[index] <= 1'b0;
            end
        end
    end
endmodule