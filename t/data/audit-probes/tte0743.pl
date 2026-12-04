"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } my @o; for my $e ($1, c()) { push @o, $e // "u" } print "@o\n";
