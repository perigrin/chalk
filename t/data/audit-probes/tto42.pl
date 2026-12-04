sub c1 { my $x = shift; $x and return "t"; split /,/, $_[0] } my @a = c1(0, ""); my @b = c1(0, "a,b"); print scalar(@a), scalar(@b), "\n";
