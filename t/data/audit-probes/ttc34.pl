sub c1 { my $x = shift; last if 0; return "t" if $x; (), } my @a = c1(0); print scalar(@a), "\n";
