my %rank = (lo => 0, mid => 1, hi => 2); my @s = sort { $rank{$a} <=> $rank{$b} } qw(hi lo mid lo); print "@s\n";
