sub f { for (my $x = $_[0]) { s/a/A/; return "$x $_[0]" } } my $v = 'ab'; print f($v), " $v\n";
