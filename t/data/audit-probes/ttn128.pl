my $x = "a"; sub g { $x = 9; "@_" } print g($x =~ s/z/b/r), "\n";
