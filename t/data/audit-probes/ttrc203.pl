my $x = "a"; my $k = 1; sub c { $x = 9; "c" } my %t = (v => $k ? $x : "d", w => c()); print $t{v} // "u", "\n";
