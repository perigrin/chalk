my %h = (a => 1); my @e = (); my $u; { no warnings; print "[$h{b}][@e][$u][@h{'a','b'}][$e[0]]\n"; }
