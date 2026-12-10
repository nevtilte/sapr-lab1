`timescale 1ns / 1ps

module tb_top;
    logic        pclk;
    logic        presetn;
    logic        psel;
    logic        penable;
    logic        pwrite;
    logic [31:0] paddr;
    logic [31:0] pwdata;
    logic [31:0] prdata;
    logic        pready;
    logic        pslverr;

    parameter p_device_offset = 32'h7000_0000;
    logic [31:0] address;
    logic [31:0] data_to_device;
    logic [31:0] data_from_device;

    apb_master MASTER (
        .pclk    (pclk),
        .presetn (presetn),
        .paddr   (paddr),
        .pwdata  (pwdata),
        .psel    (psel),
        .penable (penable),
        .pwrite  (pwrite),
        .pready  (pready),
        .pslverr (pslverr),
        .prdata  (prdata)
    );

    apb_slave DUT (
        .pclk    (pclk),
        .presetn (presetn),
        .paddr   (paddr),
        .pwdata  (pwdata),
        .psel    (psel),
        .penable (penable),
        .pwrite  (pwrite),
        .pready  (pready),
        .pslverr (pslverr),
        .prdata  (prdata)
    );

    always #10ns pclk = ~pclk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_top);

        pclk    = 1'b0;
        presetn = 1'b1;

        repeat (5) @(posedge pclk);
        presetn = 1'b0;
        repeat (5) @(posedge pclk);
        presetn = 1'b1;
        repeat (5) @(posedge pclk);

        $display("=== START SIMULATION ===");

        // 1. Проверка нечетного значения по 0x0 -> вернет 32'h5555_5555
        address = p_device_offset + 32'h0;
        data_to_device = 32'h1;
        MASTER.apb_write(address, data_to_device);
        MASTER.apb_read(address, data_from_device);
        $display("[TB] Check p.8 (odd): Addr=0x%h, Wrote=0x%h, Read=0x%h", address, data_to_device, data_from_device);

        // 2. Адрес 0x0: Номер в списке (12)
        address = p_device_offset + 32'h0;
        data_to_device = 32'd12;
        MASTER.apb_write(address, data_to_device);
        MASTER.apb_read(address, data_from_device);
        $display("[TB] Group ID (12): Addr=0x%h, Wrote=0x%h, Read=0x%h", address, data_to_device, data_from_device);

        // 3. Адрес 0x4: Дата (10.12.2026)
        address = p_device_offset + 32'h4;
        data_to_device = 32'h10122026;
        MASTER.apb_write(address, data_to_device);
        MASTER.apb_read(address, data_from_device);
        $display("[TB] Date (10.12.2026): Addr=0x%h, Wrote=0x%h, Read=0x%h", address, data_to_device, data_from_device);

        // 4. Адрес 0x8: Фамилия (TOLU)
        address = p_device_offset + 32'h8;
        data_to_device = "TOLU";
        MASTER.apb_write(address, data_to_device);
        MASTER.apb_read(address, data_from_device);
        $display("[TB] Surname (TOLU): Addr=0x%h, Wrote=0x%h, Read=0x%h (%s)", address, data_to_device, data_from_device, data_from_device);

        // 5. Адрес 0xC: Имя (BAYZ)
        address = p_device_offset + 32'hC;
        data_to_device = "BAYZ";
        MASTER.apb_write(address, data_to_device);
        MASTER.apb_read(address, data_from_device);
        $display("[TB] Name (BAYZ): Addr=0x%h, Wrote=0x%h, Read=0x%h (%s)", address, data_to_device, data_from_device, data_from_device);

        $display("=== END SIMULATION ===");
        repeat (10) @(posedge pclk);
        $finish();
    end

endmodule