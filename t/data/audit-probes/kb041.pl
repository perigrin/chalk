my @a = (1, 2, 3); my $r = \@a; my $last = $#{$r}; $#a = 0; print "$last ", scalar(@a), "\n";
