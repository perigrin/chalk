my $x = 1; sub c { $x = 9; "c" } my %t = (v => $x += 0, w => c()); print $t{v} // "u", "\n";
