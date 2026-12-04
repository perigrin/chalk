my $x = "a"; my @l = (($x =~ s/a/b/r), $x .= "z", ($x =~ s/z/y/r)); print "@l\n";
