my @a = (1, 2, 3); my $r = \$a[1]; my @g = splice(@a, 1, 1); $$r = 'z'; print "@a @g\n";
