sub c1 { my $x = shift; { $x++ } } my @a = c1(0); print scalar(@a), "@a\n";
