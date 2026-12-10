my @a = (1 .. 5); my $r = \$a[3]; splice @a, 0, 2; $$r = 'z'; print "@a\n";
