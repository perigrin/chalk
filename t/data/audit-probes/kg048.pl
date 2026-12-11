sub sub_ul { local $_ = $_[0]; print "<$_>" } my %h = (a => 'ab', b => 'cd'); my @r = grep { sub_ul($_); $_ .= '!'; 1 } @h{qw(a b)}; print "[@r][$h{a}$h{b}]\n";
