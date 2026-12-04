my $x = 0; my $i = 0; OUT: while ($i < 3) { $i++; my $j = 0; while ($j < 3) { $j++; next OUT if $j == 2; $x += $j } } print "$x$i\n";
