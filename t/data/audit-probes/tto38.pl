sub c1 { my $x = shift; $x and return "t"; grep { $_ > 5 } @_ } my @a = c1(0, 1, 2); my @b = c1(0, 6, 7); print scalar(@a), scalar(@b), "\n";
