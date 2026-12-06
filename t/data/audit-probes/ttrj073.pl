sub e0 { () } sub t { my $x = shift; return "n" if $x; goto &e0 } my @a = t(0); print scalar(@a), "\n";
