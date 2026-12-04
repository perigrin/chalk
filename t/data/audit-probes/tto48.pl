sub c1 { my $x = shift; $x and return "t"; ((), "a", ()) } my @a = c1(0); print scalar(@a), "@a\n";
