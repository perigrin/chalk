my $f = 1; my @e; @e = ([1, 2], [3]) if $f; print scalar(@e), "@{$e[0]}\n";
