sub g { my ($r) = \(@_); $$r .= '!' } my $x = 'ab'; g($x); print "[$x]\n";
