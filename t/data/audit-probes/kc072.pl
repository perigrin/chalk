my %h = (a => 1); my @r = map { \$h{$_} } qw(a b); ${ $r[1] } = 2; print join(',', map { "$_$h{$_}" } sort keys %h), "\n";
