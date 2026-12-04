sub c1 { my $x = shift; $x and return "t" } my @a = c1(0); print scalar(@a), "[$a[0]]\n";
