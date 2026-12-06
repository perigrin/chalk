my @w = qw(pear Apple fig apple Pear FIG); my %s; my @u = grep { !$s{lc $_}++ } sort { lc $a cmp lc $b or $a cmp $b } @w; print "@u\n";
