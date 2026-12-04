my $j = "o"; OUT: for $j (1..3) { for my $k (1..2) { next OUT if $k == 2 } } print "$j\n";
