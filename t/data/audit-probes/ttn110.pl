sub c1 { my $x = shift; if ($x) { return "t" } ((), ()) } my @a = c1(0); print scalar(@a), "\n";
