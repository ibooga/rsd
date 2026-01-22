// Copyright 2019- RSD contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.

//
// DCache Byte-Enable Tests (D15-D20)
//
// Tests partial writes using byte enable signals
//

task automatic run_dcache_byteenable_tests();
    print_group_header("DCache Byte-Enable Tests");

    test_D15_write_lower_bytes();
    test_D16_write_upper_bytes();
    test_D17_write_alternating_bytes();
    test_D18_write_single_byte();
    test_D19_sequential_partial_writes();
    test_D20_byte_enable_preserves_others();

    print_group_footer();
endtask

// ---------------------------------------------------------------------------
// D15: Write only lower 4 bytes
// ---------------------------------------------------------------------------
task automatic test_D15_write_lower_bytes();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00004000;

    // Fill line with known pattern
    dcache_fill_line(0, addr);
    dcache_write_full(addr, 64'hFFFF_FFFF_FFFF_FFFF, hit);

    // Write only lower 4 bytes (bytes 0-3)
    dcache_write(addr, 64'h0000_0000_AAAA_AAAA, 8'b00001111, hit);

    // Read back and verify
    dcache_read(0, addr, hit, data);

    // Expected: upper 4 bytes = 0xFFFFFFFF, lower 4 bytes = 0xAAAAAAAA
    if (data == 64'hFFFF_FFFF_AAAA_AAAA)
        report_pass("D15", "Write lower 4 bytes only");
    else
        report_fail("D15", "Write lower 4 bytes only",
                    $sformatf("Expected 0xFFFFFFFFAAAAAAAA, got 0x%016h", data));
endtask

// ---------------------------------------------------------------------------
// D16: Write only upper 4 bytes
// ---------------------------------------------------------------------------
task automatic test_D16_write_upper_bytes();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00004008;

    // Fill line with known pattern
    dcache_fill_line(0, addr);
    dcache_write_full(addr, 64'hFFFF_FFFF_FFFF_FFFF, hit);

    // Write only upper 4 bytes (bytes 4-7)
    dcache_write(addr, 64'hBBBB_BBBB_0000_0000, 8'b11110000, hit);

    // Read back and verify
    dcache_read(0, addr, hit, data);

    // Expected: upper 4 bytes = 0xBBBBBBBB, lower 4 bytes = 0xFFFFFFFF
    if (data == 64'hBBBB_BBBB_FFFF_FFFF)
        report_pass("D16", "Write upper 4 bytes only");
    else
        report_fail("D16", "Write upper 4 bytes only",
                    $sformatf("Expected 0xBBBBBBBBFFFFFFFF, got 0x%016h", data));
endtask

// ---------------------------------------------------------------------------
// D17: Write alternating bytes
// ---------------------------------------------------------------------------
task automatic test_D17_write_alternating_bytes();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00004010;

    // Fill line with known pattern (all 0xFF)
    dcache_fill_line(0, addr);
    dcache_write_full(addr, 64'hFFFF_FFFF_FFFF_FFFF, hit);

    // Write alternating bytes (bytes 0, 2, 4, 6)
    dcache_write(addr, 64'hCC00_CC00_CC00_CC00, 8'b01010101, hit);

    // Read back and verify
    dcache_read(0, addr, hit, data);

    // Expected: bytes 1,3,5,7 = 0xFF, bytes 0,2,4,6 = 0xCC
    // That's 0xFF_CC_FF_CC_FF_CC_FF_CC = 0xFFCCFFCCFFCCFFCC
    if (data == 64'hFFCC_FFCC_FFCC_FFCC)
        report_pass("D17", "Write alternating bytes");
    else
        report_fail("D17", "Write alternating bytes",
                    $sformatf("Expected 0xFFCCFFCCFFCCFFCC, got 0x%016h", data));
endtask

// ---------------------------------------------------------------------------
// D18: Write single byte
// ---------------------------------------------------------------------------
task automatic test_D18_write_single_byte();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00004018;

    // Fill line with zeros
    dcache_fill_line(0, addr);
    dcache_write_full(addr, 64'h0000_0000_0000_0000, hit);

    // Write single bytes at different positions
    dcache_write(addr, 64'h0000_0000_0000_00AA, 8'b00000001, hit);  // byte 0
    dcache_write(addr, 64'h0000_0000_0000_BB00, 8'b00000010, hit);  // byte 1
    dcache_write(addr, 64'hCC00_0000_0000_0000, 8'b10000000, hit);  // byte 7

    // Read back and verify
    dcache_read(0, addr, hit, data);

    // Expected: byte7=0xCC, byte1=0xBB, byte0=0xAA, others=0x00
    if (data == 64'hCC00_0000_0000_BBAA)
        report_pass("D18", "Write single bytes");
    else
        report_fail("D18", "Write single bytes",
                    $sformatf("Expected 0xCC00000000000BBAA, got 0x%016h", data));
endtask

// ---------------------------------------------------------------------------
// D19: Sequential partial writes build up data
// ---------------------------------------------------------------------------
task automatic test_D19_sequential_partial_writes();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00004020;

    // Start with zeros
    dcache_fill_line(0, addr);
    dcache_write_full(addr, 64'h0000_0000_0000_0000, hit);

    // Build up data with sequential partial writes
    dcache_write(addr, 64'h0000_0000_0000_0011, 8'b00000001, hit);  // byte 0 = 0x11
    dcache_write(addr, 64'h0000_0000_0000_2200, 8'b00000010, hit);  // byte 1 = 0x22
    dcache_write(addr, 64'h0000_0000_0033_0000, 8'b00000100, hit);  // byte 2 = 0x33
    dcache_write(addr, 64'h0000_0000_4400_0000, 8'b00001000, hit);  // byte 3 = 0x44
    dcache_write(addr, 64'h0000_0055_0000_0000, 8'b00010000, hit);  // byte 4 = 0x55
    dcache_write(addr, 64'h0000_6600_0000_0000, 8'b00100000, hit);  // byte 5 = 0x66
    dcache_write(addr, 64'h0077_0000_0000_0000, 8'b01000000, hit);  // byte 6 = 0x77
    dcache_write(addr, 64'h8800_0000_0000_0000, 8'b10000000, hit);  // byte 7 = 0x88

    // Read back and verify
    dcache_read(0, addr, hit, data);

    if (data == 64'h8877_6655_4433_2211)
        report_pass("D19", "Sequential partial writes");
    else
        report_fail("D19", "Sequential partial writes",
                    $sformatf("Expected 0x8877665544332211, got 0x%016h", data));
endtask

// ---------------------------------------------------------------------------
// D20: Verify partial writes don't affect other bytes
// ---------------------------------------------------------------------------
task automatic test_D20_byte_enable_preserves_others();
    logic hit;
    DCacheLinePath data;
    automatic PhyAddrPath addr = 32'h00004028;

    // Initialize with distinct pattern in each byte
    dcache_fill_line(0, addr);
    dcache_write_full(addr, 64'h0807_0605_0403_0201, hit);

    // Overwrite only byte 3 (should be 0x04)
    dcache_write(addr, 64'h0000_0000_FF00_0000, 8'b00001000, hit);

    // Read back
    dcache_read(0, addr, hit, data);

    // Expected: byte 3 changed to 0xFF, others unchanged
    if (data == 64'h0807_0605_FF03_0201)
        report_pass("D20", "Partial write preserves other bytes");
    else
        report_fail("D20", "Partial write preserves other bytes",
                    $sformatf("Expected 0x08070605FF030201, got 0x%016h", data));
endtask
