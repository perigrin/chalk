my $b = { n => 0 }; my @k = map { $b->{cells}{$_} //= $b->{n}++ } qw(x y x z); print "@k $b->{n}\n";
