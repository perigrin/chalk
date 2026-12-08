my %c = (a => 0); for my $w (qw(a b a)) { $c{$w} //= 0; $c{$w} += 1 } print join(',', map { "$_$c{$_}" } sort keys %c), "\n";
