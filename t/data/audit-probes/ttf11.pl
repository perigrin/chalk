my $x = "aa"; sub c { $x = 9; "c" } my @l = (($x =~ s/a/b/gr), c()); print "@l\n";
