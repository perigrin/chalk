my @a = (1, 2, 3); my $r = \$a[1]; $$r .= 'x'; $$r x= 2; print "@a\n";
