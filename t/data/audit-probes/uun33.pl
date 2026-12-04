sub c1 { my $x = shift; $x // return "f"; () } my @a = c1(1); print scalar(@a), "\n";
