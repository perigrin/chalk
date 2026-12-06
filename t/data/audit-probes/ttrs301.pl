sub c1 { my $x = shift; { last } } my @a = c1(0); print scalar(@a), "\n";
