my $j = "o"; my @o; for $j (1..3) { push @o, sub { $j }; last if $j == 2 } print $j, map({ $_->() } @o), "\n";
