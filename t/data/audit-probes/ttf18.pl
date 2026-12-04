my $x = "a"; sub c { $x = 9; "c" } my @l = (($x =~ s/a/uc("q")/er), c()); print "@l\n";
