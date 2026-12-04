my @re = (qr/a/, qr/b/i, qr/^c$/); my @s = ("a", "B", "cc"); print join(",", map { my $s = $_; scalar grep { $s =~ $_ } @re } @s), "\n";
