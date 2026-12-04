sub c1 { my $x = shift; $x and $x++; () } my @a = c1(0); print scalar(@a), "\n";
