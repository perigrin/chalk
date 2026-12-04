my $x = "a"; sub c { $x = 9; "c" } my @l = (($x =~ s/(a)/$1$1/r), c()); print "@l\n";
