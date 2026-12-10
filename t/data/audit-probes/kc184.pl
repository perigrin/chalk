sub f { (my $x = shift) .= 'z'; $x } my $v = 'ab'; print f($v), " $v\n";
