my $r = [1, 2]; my $keep = $r; sub c { $r = [7, 8]; "c" } my @o; for my $e ($r->@*, c()) { push @o, $e // "u" } print "@o\n";
