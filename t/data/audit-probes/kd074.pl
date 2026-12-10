my %h = (a => 'x', b => 'y'); $_ .= 'z' for @h{qw(a b)}; print "$h{a}$h{b}\n";
