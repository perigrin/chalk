my @a = (1, 2, 3); my $r = \$a[1]; shift @a; $$r = 'z'; print "@a\n";
