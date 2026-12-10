sub f { my $x; my $q = \($x = $_[0]); $$q .= 'z'; "$x $_[0]" } my $v = 'ab'; print f($v), " $v\n";
