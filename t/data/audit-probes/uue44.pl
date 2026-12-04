my @a = (1,2,3); my $i = 1; $a[$i] = $i = 0; print "@a\n"; ($a[$i], $i) = (7, 2); print "@a$i\n";
