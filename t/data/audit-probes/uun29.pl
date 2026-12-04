sub c1 { my $x = shift; $x and return "t"; () } my @a = c1(1); print scalar(@a), "\n";
