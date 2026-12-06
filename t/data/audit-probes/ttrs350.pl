sub e0 { () } my $k = 1; my @a = ("a", $k ? e0() : "n", "b"); print scalar(@a), "\n";
