my $j = "o"; my $c = sub { $j }; for $j (1..2) { print $c->() } print "$j\n";
