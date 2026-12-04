my $j = "o"; my $c = sub { $j }; for $j (1..3) { last if $j == 2 } print $c->(), "\n";
