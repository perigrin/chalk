sub sub_ul { local $_ = $_[0]; print "<$_>" } my @a = ('ab', 'cd'); my @r = map { sub_ul($_); $_ .= '!'; $_ } @a; print "[@r][@a]\n";
