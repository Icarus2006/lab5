// Define top-level testbench
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// Top level has no inputs or outputs
// It only needs to instantiate CPU, Drive the inputs to CPU (clock, reset)
// and monitor the outputs. This is what all testbenches do.


`timescale 1ns/1ps
`define CLOCK_PERIOD 10

/******** This is the CPU testbench module *******/
module cpu_tb();

    integer i;
    integer f;

    reg clock;
    reg reset;
    wire [8*25:1] stringvar;

    localparam N = 32;

    // ------------------------------------------------------------
    // Instantiate CPU
    // ------------------------------------------------------------
    CPU cpu0 (
        .clock (clock),
        .reset (reset)
    );


    // ------------------------------------------------------------
    // Clock generation
    // ------------------------------------------------------------
    initial begin
        clock = 1'b0;
        forever #(`CLOCK_PERIOD / 2) clock <= ~clock;
    end


    // ------------------------------------------------------------
    // Load instruction memory
    // ------------------------------------------------------------
    initial begin
        $readmemh("program.hex", cpu0.cpu_IMem.data);
    end


    // ------------------------------------------------------------
    // Waveform dump
    // ------------------------------------------------------------
    initial begin
        $dumpfile("tb_dumpfile.vcd");
        $dumpvars(0, cpu_tb);

      for (i = 0; i < 32; i = i + 1) begin
          $dumpvars(1, cpu0.cpu_regs.data[i]);
          $dumpvars(1, cpu0.cpu_IMem.data[i]);
          $dumpvars(1, cpu0.cpu_DMem.data[i]);
      end
    end


    // ------------------------------------------------------------
    // Register initialization: x_i = i
    //
    // This should be done AFTER reset is released, because reset may clear
    // the register file.
    // ------------------------------------------------------------
    task init_registers;
     begin
        for (i = 0; i < 32; i = i + 1) begin
            cpu0.cpu_regs.data[i] = i;
        end

        // RISC-V x0 must always be zero.
        cpu0.cpu_regs.data[0] = 32'b0;
     end
    endtask


    // ------------------------------------------------------------
    // Print registers
    // ------------------------------------------------------------
    task print_registers;
      begin
         $display("\nFinal register values:");
         $display("----------------------");

         for (i = 0; i < 32; i = i + 1) begin
            $display("x%0d = %0d = 0x%08h",
                 i,
                 cpu0.cpu_regs.data[i],
                 cpu0.cpu_regs.data[i]);
         end
      end
    endtask

    // ------------------------------------------------------------
    //  Initialization, Input Generation and Result Checking   
    //------------------------------------------------------------
  initial begin
    f = $fopen("output.txt", "w");

    reset = 1'b0;

    // Keep reset active for a few cycles
    #(4.25 * `CLOCK_PERIOD);

    reset = 1'b1;
    #1;

    // Initialize registers: x[i] = i
    init_registers();

    // Run long enough for all instructions to execute
    // and for the pipeline to drain.
    repeat (100) @(posedge clock);

    $fwrite(f, "\nFinal register checks:\n");
    $fwrite(f, "----------------------\n");

    $fwrite(f, "x0  = %0d : %s\n", cpu0.cpu_regs.data[0],
             (cpu0.cpu_regs.data[0]  == 0) ? "PASS" : "FAIL");
             
    $fwrite(f, "x1  = %0d : %s\n", cpu0.cpu_regs.data[1],
             (cpu0.cpu_regs.data[1]  == 1) ? "PASS" : "FAIL");

    $fwrite(f, "x2  = %0d : %s\n", cpu0.cpu_regs.data[2],
             (cpu0.cpu_regs.data[2]  == 28) ? "PASS" : "FAIL");

    $fwrite(f, "x3  = %0d : %s\n", cpu0.cpu_regs.data[3],
             (cpu0.cpu_regs.data[3]  == 3) ? "PASS" : "FAIL");

    $fwrite(f, "x4  = %0d : %s\n", cpu0.cpu_regs.data[4],
             (cpu0.cpu_regs.data[4]  == 28) ? "PASS" : "FAIL");

   $fwrite(f, "x5  = %0d : %s\n", cpu0.cpu_regs.data[5],
             (cpu0.cpu_regs.data[5]  == 5) ? "PASS" : "FAIL");
                 
    $fwrite(f, "x6  = %0d : %s\n", cpu0.cpu_regs.data[6],
             (cpu0.cpu_regs.data[6]  == 6) ? "PASS" : "FAIL");

    $fwrite(f, "x7  = %0d : %s\n", cpu0.cpu_regs.data[7],
             (cpu0.cpu_regs.data[7]  == 7) ? "PASS" : "FAIL");

    $fwrite(f, "x8  = %0d : %s\n", cpu0.cpu_regs.data[8],
             (cpu0.cpu_regs.data[8]  == 24) ? "PASS" : "FAIL");

    $fwrite(f, "x9  = %0d : %s\n", cpu0.cpu_regs.data[9],
             (cpu0.cpu_regs.data[9]  == 56) ? "PASS" : "FAIL");

    $fwrite(f, "x13 = %0d : %s\n", cpu0.cpu_regs.data[13],
             (cpu0.cpu_regs.data[13] == 31) ? "PASS" : "FAIL");

    $fwrite(f, "x14 = %0d : %s\n", cpu0.cpu_regs.data[14],
             (cpu0.cpu_regs.data[14] == 31) ? "PASS" : "FAIL");

    $fwrite(f, "x19 = %0d : %s\n", cpu0.cpu_regs.data[19],
             (cpu0.cpu_regs.data[19] == 16) ? "PASS" : "FAIL");

    $fwrite(f, "x29 = %0d : %s\n", cpu0.cpu_regs.data[29],
             (cpu0.cpu_regs.data[29] == 1) ? "PASS" : "FAIL");

    $fwrite(f, "\nFinal data memory checks:\n");
    $fwrite(f, "-------------------------\n");

    // x12 = 12 initially.
    // sw x31, 4(x12) writes to byte address 16.
    // addr[11:2] = 4, so DMem[4] = 31.
    $fwrite(f, "DMem[4] = %0d : %s\n", cpu0.cpu_DMem.data[4],
             (cpu0.cpu_DMem.data[4] == 31) ? "PASS" : "FAIL");

    // sw x28, 8(x12) writes to byte address 20.
    // addr[11:2] = 5, so DMem[5] = 28.
    $fwrite(f, "DMem[5] = %0d : %s\n", cpu0.cpu_DMem.data[5],
             (cpu0.cpu_DMem.data[5] == 28) ? "PASS" : "FAIL");

    $fwrite(f, "\nTest completed.\n");

    $fclose(f);
    $finish;
  end

endmodule

