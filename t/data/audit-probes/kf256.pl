my $x = 'ab'; sub f :lvalue { $x } f() .= '!'; print "[$x]\n";
