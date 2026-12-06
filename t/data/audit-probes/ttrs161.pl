my $x = 1; sub c { $x = 9; 2 } my $s = substr("abcdef", $x, c()); print "$s\n";
