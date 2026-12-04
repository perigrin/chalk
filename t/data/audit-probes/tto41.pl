sub c1 { my $x = shift; $x and return "t"; sort @_ } my @a = c1(0); my @b = c1(0, 6, 7); print scalar(@a), scalar(@b), "\n";
