my $x = "a"; sub c { $x = 9; "c" } my %t = (v => substr($x, 0, 1), w => c()); print $t{v} // "u", "\n";
