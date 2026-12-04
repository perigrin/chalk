my $x = "a"; sub g { $_[0] = 9; "@_" } print g($x =~ s/z/b/r), $x, "\n";
