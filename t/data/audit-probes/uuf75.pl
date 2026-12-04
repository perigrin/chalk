my $x = 1; sub ch { $x = 7; 0 } my @c = (($x) x 2, ch()); print "@c\n"; my @d = ((1) x 2, ch()); print "@d\n";
