sub sub_ul { local $_ = $_[0]; print "<$_>" } my @a = ('ab', 'cd'); for my $e (@a) { sub_ul($e); $e .= '!'; print "[$e]" } print "[@a]\n";
