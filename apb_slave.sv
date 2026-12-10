module apb_slave (
    input  logic        pclk,     // синхросигнал
    input  logic        presetn,  // сигнал сброса (инверсный)
    input  logic [31:0] paddr,    // адрес обращения
    input  logic [31:0] pwdata,   // данные для записи
    input  logic        psel,     // признак выбора устройства
    input  logic        penable,  // признак активной транзакции
    input  logic        pwrite,   // признак операции записи
    output logic        pready,   // признак готовности от устройства
    output logic        pslverr,  // признак ошибки при обращении
    output logic [31:0] prdata    // прочитанные данные
);

    logic [31:0] register_with_some_name; // 0x0
    logic [31:0] reg_date;                // 0x4
    logic [31:0] reg_surname;             // 0x8
    logic [31:0] reg_name;                // 0xC

    enum logic [1:0] {
        APB_SETUP,
        APB_W_ENABLE,
        APB_R_ENABLE
    } apb_st;

    always_ff @(posedge pclk) begin
        if (!presetn) begin
            prdata                  <= 32'h0;
            pslverr                 <= 1'b0;
            pready                  <= 1'b0;
            register_with_some_name <= 32'h0;
            reg_date                <= 32'h0;
            reg_surname             <= 32'h0;
            reg_name                <= 32'h0;
            apb_st                  <= APB_SETUP;
        end else begin
            case (apb_st)
                APB_SETUP: begin
                    prdata  <= 32'h0;
                    pready  <= 1'b0;
                    pslverr <= 1'b0;
                    if (psel && !penable) begin
                        if (pwrite)
                            apb_st <= APB_W_ENABLE;
                        else
                            apb_st <= APB_R_ENABLE;
                    end
                end

                APB_W_ENABLE: begin
                    if (psel && penable && pwrite) begin
                        pready <= 1'b1;
                        case (paddr[7:0])
                            8'h0: begin
                                if (pwdata[0] == 1'b0)
                                    register_with_some_name <= 32'hAAAA_AAAA;
                                else
                                    register_with_some_name <= 32'h5555_5555;
                                $display("[SLAVE] Write 0x0: pwdata=0x%h -> saved=0x%h", pwdata, (pwdata[0] == 1'b0) ? 32'hAAAA_AAAA : 32'h5555_5555);
                            end
                            8'h4: begin
                                reg_date <= pwdata;
                                $display("[SLAVE] Write 0x4 (Date): 0x%h", pwdata);
                            end
                            8'h8: begin
                                reg_surname <= pwdata;
                                $display("[SLAVE] Write 0x8 (Surname): 0x%h (%s)", pwdata, pwdata);
                            end
                            8'hC: begin
                                reg_name <= pwdata;
                                $display("[SLAVE] Write 0xC (Name): 0x%h (%s)", pwdata, pwdata);
                            end
                            default: begin
                                pslverr <= 1'b1;
                                $display("[SLAVE] Error: Invalid write address 0x%h", paddr);
                            end
                        endcase
                        apb_st <= APB_SETUP;
                    end
                end

                APB_R_ENABLE: begin
                    if (psel && penable && !pwrite) begin
                        pready <= 1'b1;
                        case (paddr[7:0])
                            8'h0: begin
                                prdata <= register_with_some_name;
                                $display("[SLAVE] Read 0x0: 0x%h", register_with_some_name);
                            end
                            8'h4: begin
                                prdata <= reg_date;
                                $display("[SLAVE] Read 0x4: 0x%h", reg_date);
                            end
                            8'h8: begin
                                prdata <= reg_surname;
                                $display("[SLAVE] Read 0x8: 0x%h (%s)", reg_surname, reg_surname);
                            end
                            8'hC: begin
                                prdata <= reg_name;
                                $display("[SLAVE] Read 0xC: 0x%h (%s)", reg_name, reg_name);
                            end
                            default: begin
                                pslverr <= 1'b1;
                                $display("[SLAVE] Error: Invalid read address 0x%h", paddr);
                            end
                        endcase
                        apb_st <= APB_SETUP;
                    end
                end

                default: begin
                    apb_st <= APB_SETUP;
                end
            endcase
        end
    end

endmodule