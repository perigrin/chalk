my $x = 7; my $r = do { for $x (1..3) { last if $x == 2 } $x }; print "$r\n";
