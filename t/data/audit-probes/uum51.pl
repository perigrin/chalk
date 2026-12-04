my @a; if (1) { @a = (0) x 3 } else { @a = (9) x 3 } $a[0] = 1; print "@a\n"; my @b; for my $n (1, 2) { @b = ($n) x $n; print "@b;" } print "\n";
