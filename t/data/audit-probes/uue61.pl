my @a = (1,2,3); push @a, 4, 5; unshift @a, 0; my $p = pop @a; my $s = shift @a; print "@a|$p$s\n"; my $n = push @a, 9; my $m = unshift @a, 8; print "$n$m\n";
