my $x = 1; sub c { $x = 9; "c" } print STDERR $x, c(), "\n"; print "$x\n";
