module apb_master (
    input  logic        pclk,
    input  logic        presetn,
    output logic [31:0] paddr,
    output logic [31:0] pwdata,
    output logic        psel,
    output logic        penable,
    output logic        pwrite,
    input  logic        pready,
    input  logic        pslverr,
    input  logic [31:0] prdata
);

    initial begin
        psel    = 1'b0;
        penable = 1'b0;
        pwrite  = 1'b0;
        paddr   = 32'h0;
        pwdata  = 32'h0;
    end

    // Задача записи по протоколу APB
    task apb_write(input [31:0] addr, input [31:0] data);
        wait ((penable == 1'b0) && (pready == 1'b0));
        @(posedge pclk);
        psel    <= 1'b1;
        paddr   <= addr;
        pwdata  <= data;
        pwrite  <= 1'b1;
        @(posedge pclk);
        penable <= 1'b1;
        @(posedge pclk);
        wait (pready == 1'b1);
        @(posedge pclk);
        psel    <= 1'b0;
        penable <= 1'b0;
        pwrite  <= 1'b0;
        @(posedge pclk);
    endtask

    // Задача чтения по протоколу APB
    task apb_read(input [31:0] addr, output logic [31:0] data);
        wait ((penable == 1'b0) && (pready == 1'b0));
        @(posedge pclk);
        psel    <= 1'b1;
        pwrite  <= 1'b0;
        paddr   <= addr;
        @(posedge pclk);
        penable <= 1'b1;
        @(posedge pclk);
        wait (pready == 1'b1);
        data    <= prdata;
        @(posedge pclk);
        psel    <= 1'b0;
        penable <= 1'b0;
        @(posedge pclk);
    endtask

endmodule