my $j = "o"; OUT: for my $i (1..2) { for $j (1..3) { last OUT if $j == 2 } } print "$j\n";
