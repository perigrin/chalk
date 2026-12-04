my @a = (1,2,3); my $i = 0; $a[$i] += ($i = 2); print "@a\n"; $a[$i++] .= $i; print "@a\n";
