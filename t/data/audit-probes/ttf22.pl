my $x = "a"; my ($y, $z) = ($x =~ s/a/b/r, $x =~ tr/a/c/r); print "$y$z$x\n";
