my $f = 1; my @a = $f ? (0) x 3 : (1) x 2; my @b = !$f ? (0) x 3 : (1) x 2; print "@a|@b\n"; my @c = ((0) x 2, (1) x 2); my @d = (0) x 2 if $f; print "@c|@d\n";
