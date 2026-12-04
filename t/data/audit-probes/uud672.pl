$, = ""; my $s = join ",", map { $_ // "u" } $0 ne "", do { $0 = "z"; "d" }; print "$s\n";
