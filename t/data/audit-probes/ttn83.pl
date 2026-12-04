my $x = 1; my $y = 5; sub inc { $_++ for @_ } inc((($x, $y) = ($y, $x))); print "$x$y\n";
