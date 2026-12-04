my $x = 1; my $z; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } (($z // $x), c())[0, 1]), "\n";
