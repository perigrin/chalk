my @e = (1, 2); sub r { my $x = shift; return "t" if $x; each @e } my @a = r(0); print scalar(@a), "@a\n";
