my $r = [1, 2]; my $keep = $r; sub c { $r = [7, 8]; "c" } print join(",", map { $_ // "u" } ($r->@*, c())[0, 1]), "\n";
