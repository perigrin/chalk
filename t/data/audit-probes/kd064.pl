sub f { (my $x = $_[0]) =~ tr/a/A/; "$x $_[0]" } my $v = 'ab'; print f($v), "\n";
