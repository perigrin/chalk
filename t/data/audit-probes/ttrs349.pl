sub e0 { () } my $k = 1; my @a = ($k ? e0() : "n"); print scalar(@a), "\n";
