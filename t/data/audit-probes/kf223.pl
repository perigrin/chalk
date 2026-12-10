sub g { while (defined(my $x = shift)) { $x .= '!'; print "[$x]" } } my $y = 'ab'; g($y, 'cd'); print "[$y]\n";
