my $x = "a"; sub c { $x = 9; "c" } print uc($x =~ s/a/b/r), c(), "\n";
