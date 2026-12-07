my (@order, %seen); for my $x (qw(b a b c a)) { push @order, $x unless $seen{$x}++ } print "@order ", scalar(keys %seen), "\n";
