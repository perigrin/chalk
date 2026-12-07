my $v = $ENV{CHALK_NO_SUCH} // 1.5; print '0x' . uc unpack('H16', pack('d>', 0 + $v)), "\n";
