my $x = "a"; my $r = \$x; my @l = (($$r =~ s/z/b/r), ($x = 9)); print "@l\n";
