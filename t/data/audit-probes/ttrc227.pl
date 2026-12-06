my $x = "a"; sub c { $x = 9; "c" } my %t = (v => do { 1; $x }, w => c()); print $t{v} // "u", "\n";
