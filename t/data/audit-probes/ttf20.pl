my $x = "abc"; sub c { $x = 9; "c" } my @l = ((($x =~ s/a/b/r) =~ s/c/d/r), c()); print "@l\n";
