my %h = (a => 1, b => 2, c => 3); my ($p, $q) = @h{qw(a c)}; my @d = delete @h{qw(a b)}; print "$p$q @d ", join(',', keys %h), "\n";
