my $r = {}; for (1 .. 3) { $r = { prev => $r, n => $_ } } my $c = 0; while ($r->{n}) { $c += $r->{n}; $r = $r->{prev} } print "$c\n";
