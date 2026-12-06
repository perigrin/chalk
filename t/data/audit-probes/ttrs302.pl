sub c1 { my $x = shift; { last if !$x; 5 } } my @a = c1(0); my @b = c1(1); print scalar(@a), scalar(@b), "\n";
