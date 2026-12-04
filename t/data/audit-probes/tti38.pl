my @p; N: for my $n (2..30) { for my $d (2..int(sqrt $n)) { next N unless $n % $d } push @p, $n } print "@p\n";
