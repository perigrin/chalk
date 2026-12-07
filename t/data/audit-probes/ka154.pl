my @a = map { $_ // () } (1, undef, 2); print scalar(@a), " @a\n";
