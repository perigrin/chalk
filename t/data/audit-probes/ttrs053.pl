my @a = (1, 2, 3); my $r = \$a[$#a]; $$r = 9; print "@a\n";
