my @x = ("a"); sub c { $x[0] = 9; "c" } my @l = (($x[0] =~ s/a/b/r), c()); print "@l\n";
