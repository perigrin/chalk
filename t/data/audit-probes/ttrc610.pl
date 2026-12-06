my $x = 1; sub c { $x = 9; "c" } my %t = (v => --$x, w => c()); print $t{v} // "u", "\n";
