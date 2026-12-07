my @t = (\1, [], {}, sub {}, \\1, qr/x/); print join(",", map { ref } @t), "\n";
