my $x = "a"; sub c { $x = 9; "c" } my @l = (($x =~ tr/a/b/r), c()); print join(",", @l), "\n";
