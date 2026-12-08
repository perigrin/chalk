sub g { shift; $_[0] = 'z' } my ($p, $q) = ('a', 'b'); g($p, $q); print "$p $q\n";
