my $f = 1; my @e; @e = (undef, 2) if $f; print defined $e[0] ? "d" : "u", $e[1], "\n";
