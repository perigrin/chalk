my $j = "o"; my @a = (1, 2, 3); for $j (@a) { $j *= 2; last if $j == 4 } print "$j@a\n";
