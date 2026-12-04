sub c1 { my $x = shift; return "t" if $x; (1, 2)[5, 6] } my @a = c1(0); print scalar(@a), "\n";
