sub c1 { my $x = shift; { my $y = 1; } } my @a = c1(0); print scalar(@a), "@a\n";
