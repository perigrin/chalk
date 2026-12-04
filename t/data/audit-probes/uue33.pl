my $x = 1; my $y = $x ? do { $x = 5; "a" } : "b"; print "$x$y\n";
