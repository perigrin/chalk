my $bits = ""; vec($bits, $_, 1) = 1 for 1, 3, 5; print unpack("b8", $bits), length($bits), "\n";
