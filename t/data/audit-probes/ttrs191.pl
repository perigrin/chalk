my @e = (2, 1); sub r { my $x = shift; return "t" if $x; sort @e } my @a = r(0); print scalar(@a), "@a\n";
