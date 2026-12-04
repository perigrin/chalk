my @a = (7) x 3; for my $e (@a) { $e++ } print "@a\n"; my @b = (7) x 3; $_ *= 2 for @b; print "@b\n"; my @c = ("s") x 2; s/s/t/ for @c; print "@c\n";
