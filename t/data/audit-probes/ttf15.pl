our $x = "a"; sub c { $x = 9; "c" } my @l = (($x =~ s/a/b/r), c()); print "@l\n";
