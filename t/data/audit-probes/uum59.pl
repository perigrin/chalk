{ no warnings; my @r; for my $e ((1) x 2) { push @r, eval { $e = 5; "set" } // "ro" } print "@r\n"; my @s; for my $e ((1) x 2) { push @s, eval { $e++; "inc" } // "ro" } print "@s\n"; }
