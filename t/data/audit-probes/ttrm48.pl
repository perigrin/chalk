my @s = sort { ($a =~ /(\d+)/)[0] <=> ($b =~ /(\d+)/)[0] } qw(f10 f9 f100 f1); print "@s\n";
