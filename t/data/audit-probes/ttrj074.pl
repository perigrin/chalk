sub t { my $x = shift; return "n" if $x; t2() } sub t2 { t3() } sub t3 { () } my @a = t(0); print scalar(@a), "\n";
