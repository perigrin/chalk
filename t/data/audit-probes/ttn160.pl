my $x = "a"; my $r = \($x =~ s/z/y/r); print \$x == $r ? "same" : "diff", "\n";
