sub sub_ul { local $_ = $_[0]; print "<$_>" } my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { sub_ul($e); $e .= '!'; print "[$e]" } print "[@a @b]\n";
