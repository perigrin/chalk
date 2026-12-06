my %e = (a => 1); sub r { keys %e } my @a = r(); my $n = r(); print scalar(@a), "@a$n\n";
