my $a = $ENV{CHALK_NO_SUCH} // 12; print $a ^ 5, " ", $a << 2, " ", $a >> 1, " ", (~$a & 0xFF), "\n";
