my %h; $h{$_}++ for qw(a b a c a); my @top = sort { $h{$b} <=> $h{$a} || $a cmp $b } keys %h; my %inv; push @{$inv{$h{$_}}}, $_ for sort keys %h; print "@top|$h{a}|@{$inv{1}}\n";
