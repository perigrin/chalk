our %H; $H{$_}++ for qw(a b a c a); print join(',', map { "$_=$H{$_}" } sort keys %H), "\n";
