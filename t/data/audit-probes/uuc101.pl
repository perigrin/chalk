sub f { wantarray ? "l" : "s" } my @a; $a[0] = f(); @a[1,2] = f(); my %h; $h{a} = f(); @h{"b"} = f(); print join(",", map { $_ // "u" } @a), "$h{a}$h{b}\n";
