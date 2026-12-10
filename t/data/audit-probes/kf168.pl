sub g { my $r = \$_[0]; $$r .= '!' } my $x = 'ab'; g($x); print "[$x]\n";
