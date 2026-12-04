my $deep = 0; sub d { my $n = shift; $deep = $n if $n > $deep; d($n + 1) if $n < 200; } d(1); sub sumto { my $n = shift; $n ? $n + sumto($n - 1) : 0 } print $deep, " ", sumto(300), "\n";
