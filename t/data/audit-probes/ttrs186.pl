my %e = (a => 1); sub r { my $x = shift; return "t" if $x; values %e } my @a = r(0); print scalar(@a), "@a\n";
