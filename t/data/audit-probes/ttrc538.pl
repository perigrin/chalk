my $x = "a"; sub c { $x = 9; "c" } my %t = (v => $x x 1, w => c()); print $t{v} // "u", "\n";
