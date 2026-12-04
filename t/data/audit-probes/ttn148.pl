my $x = "a"; my @l = ((($x =~ s/z/b/r) =~ s/y/b/r), ($x = 9)); print "@l\n";
