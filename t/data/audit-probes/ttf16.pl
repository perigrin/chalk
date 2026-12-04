my $x = "a"; sub c { $x = 9; "c" } my @l = ((lc($x) =~ s/a/b/r), c()); print "@l\n";
