my @s = ("aab", "ab"); for my $t (@s) { $t =~ /a/g; } print join(",", map { pos($_) } @s), "\n";
