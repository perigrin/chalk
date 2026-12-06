my $x = 1; sub c { $x = 9; "c" } my @l = ($x--, c()); print "@l\n";
