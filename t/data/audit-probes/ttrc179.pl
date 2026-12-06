my $x = "a"; sub c { $x = 9; "c" } my %t = (v => $x || "d", w => c()); print $t{v} // "u", "\n";
