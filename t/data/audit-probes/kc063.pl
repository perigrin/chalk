my @a = (1, 2, 3); my $r = \$a[0]; shift @a; $$r = 5; print "@a $$r\n";
