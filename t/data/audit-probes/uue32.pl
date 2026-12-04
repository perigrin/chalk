my $x = 1; my $y; if ($x) { $y = "a" } print "$y\n"; unless ($x) { $y = "b" } else { $y .= "c" } print "$y\n";
