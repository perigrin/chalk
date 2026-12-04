sub c1 { my $x = shift; $x and return "t"; $x ? () : () } my @a = c1(0); print scalar(@a), "\n";
