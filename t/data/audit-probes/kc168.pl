sub f { (my $x = $_[0]) .= 'z'; $x } my $v = 'ab'; print f($v), " $v\n";
