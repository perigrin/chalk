sub c1 { my $x = shift; $x and return "t"; ((), ()) } my $n = () = c1(0); my @b = (c1(0), 1); print "$n", scalar(@b), "\n";
