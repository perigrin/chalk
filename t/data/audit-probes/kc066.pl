my @a = (1, 2); my $r = \$a[0]; unshift @a, 0; $$r = 'x'; print "@a\n";
