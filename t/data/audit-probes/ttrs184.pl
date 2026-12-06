my %e; sub r { my $x = shift; return "t" if $x; keys %e } my @a = r(0); print scalar(@a), "\n";
