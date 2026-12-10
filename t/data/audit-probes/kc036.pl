my @a = ("a\n", "b\n"); my $r = \@a; chomp(@$r); print join('|', @a), "\n";
