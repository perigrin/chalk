$! = 1; my $s = join ",", map { $_ // "u" } $!+0, do { $! = 2; "d" }; print "$s\n";
