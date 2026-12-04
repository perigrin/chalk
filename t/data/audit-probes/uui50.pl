my $x = 7; my $i = 0; for $x (1..5) { $i += $x; next if $x < 3; last } print "$x$i\n";
