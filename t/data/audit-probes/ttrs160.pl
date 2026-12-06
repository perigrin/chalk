my $x = 1; sub c { $x = 9; "c" } my $s = pack("A A", $x, c()); print "$s\n";
