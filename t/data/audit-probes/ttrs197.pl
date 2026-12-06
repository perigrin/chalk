my @e = (1, 2); sub r { my $x = shift; return "t" if $x; splice(@e, 0, 2) } my @a = r(0); print scalar(@a), "@a\n";
