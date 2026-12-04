my @a = ("b", "a", "c"); my @i = sort { $a[$a] cmp $a[$b] } 0..$#a; my @s = @a[@i]; my %rank; @rank{@s} = 0..$#s; my $r = join "", map { $rank{$_} } @a; print "@i|@s|$r\n";
