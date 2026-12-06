my %e = (a => 1); sub r { my $x = shift; if ($x) { return "t" } return keys %e } my @a = r(0); print scalar(@a), "@a\n";
