my %seen; my @in = qw(a b a c b); my @u = grep { !$seen{$_}++ } @in; print "@u $seen{a}\n";
