sub sub_ul { local $_ = $_[0]; print "<$_>" } my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { sub_ul($e); $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
