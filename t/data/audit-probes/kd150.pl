my @a = (1, 2, 3); my $r = \$a[2]; unshift @a, 0; $$r = 'z'; print "@a\n";
